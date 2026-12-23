# Sinhronizacija mobilne aplikacije

Pravila po kojima mobilna aplikacija šalje operacije napravljene bez mreže.
Kôd: `apps/mobile/lib/data/local_first_shop.dart` (red) i
`apps/server/lib/src/idempotency.dart` (ključ na serveru).

## Koja operacija radi bez mreže (stavka 2)

| Operacija | Bez mreže? | Zašto |
|---|---|---|
| Otkazivanje porudžbine (kupac) | **da** | Ishod zavisi samo od stanja te porudžbine. Server ga proverava kada otkazivanje stigne i odbije ako više ne važi. Kupac na gazdinstvu bez signala mora odmah da zabeleži da odustaje. |
| Nova porudžbina | ne, samo uz mrežu | Zaliha je zajednička za sve kupce, pa o poslednjem komadu odlučuje server. Kupac ne sme da misli da je kupio nešto što možda ne postoji. |

## Čije vreme važi

Važi **vreme servera**, kada otkazivanje stigne. Vreme sa telefona (`recordedAt`
u redu) služi samo za redosled slanja. Pravilo otkazivanja zavisi od stanja
porudžbine u trenutku primene, a ne od vremena, a sat na telefonu kupca nije
pouzdan.

Odbačeno: vreme uređaja. Imalo bi smisla kada bi pravilo zavisilo od vremena
(npr. „otkazivanje do 2 h pre preuzimanja“), a kod nas ne zavisi.

## Ključ operacije

- Nastaje na telefonu **kada se operacija upiše u red** (128 nasumičnih bitova),
  čuva se u `Outbox.idempotency_key` i šalje u zaglavlju `Idempotency-Key`
  uz svaki pokušaj.
- Server za isti ključ i isti zahtev vraća sačuvan odgovor bez novog efekta
  (`Idempotent-Replayed: true`). Isti ključ sa drugim zahtevom odbija sa 422.
- Server pamti ključ **24 sata**. Red šalje pri svakom pokretanju i svakih 30 s,
  pa do servera stigne čim se veza vrati. Ako telefon bude bez mreže duže od
  24 h, ponovljeno otkazivanje i dalje nema dupli efekat: porudžbina je već
  otkazana, pa je to ista namera (odeljak „Pravilo sukoba“) i server vraća
  zatečeno stanje.

## Pravilo ponavljanja

**Kada red šalje:** odmah posle upisa u red, pa pri svakom osvežavanju:
pokretanje aplikacije, povlačenje liste nadole, „Pokušaj ponovo“ i svakih 30 s
dok je aplikacija otvorena. Operacije idu redom kojim su napravljene, jedna po
jedna, a istovremeno radi samo jedno slanje.

| Šta se desi | Primer | Šta red radi |
|---|---|---|
| Nema veze ili server ne odgovara za 10 s | avionski režim, zaustavljen server | ostaje u redu, šalje ponovo pri sledećem osvežavanju |
| Greška servera (5xx) | server pao usred obrade | isto |
| 409 `idempotency_key_in_use` | prethodni pokušaj sa istim ključem još radi | isto |
| Prijava istekla (401) | | ostaje u redu i šalje se tek kada se **isti** kupac ponovo prijavi |
| Server odbije pravilom (409 `cancellation_not_allowed`) | proizvođač je u međuvremenu počeo pripremu | izlazi iz reda, ne šalje se ponovo; razlog se čuva za kupca; porudžbina se vraća na stanje sa servera |
| Server odbije iz drugog razloga (403, 404) | | isto |
| Uspeh (200) | | izlazi iz reda; upisuje se porudžbina kakvu je vratio server |

**Posle koliko vremena:** najkasnije 30 s dok je aplikacija otvorena, i odmah pri
pokretanju. Nema rastućeg čekanja (eksponencijalnog backoff-a): jedan kupac šalje
najviše jedan zahtev na 30 s, što server lako podnese, a kupac brzo vidi da je
otkazivanje stiglo. Odbačeno: eksponencijalno čekanje, jer je nepotrebno složeno
za ovoliki saobraćaj, a kupac bi duže čekao.

**Kada staje:** kada server odgovori, bilo da prihvati ili odbije. Mrežne greške
se ponavljaju bez ograničenja broja pokušaja, jer je otkazivanje bezbedno
ponoviti (ključ i pravilo na serveru sprečavaju dupli efekat).

## Pravilo sukoba (stavka 3)

Istu porudžbinu menjaju kupac (otkazivanje, sa jednog ili više telefona) i
proizvođač (backoffice). Kada se izmene sretnu, odlučuje server:

**Važi izmena koja je prva stigla na server.** Druga se proverava nad već
izmenjenom porudžbinom, po istim pravilima prelaza kao i svaka druga
(`packages/domain`, `transitions.dart`). Server zaključa porudžbinu dok je menja,
pa dve izmene nikada ne prođu jedna preko druge.

| Prvo stiglo na server | Zatim stiže | Ishod |
|---|---|---|
| proizvođač prihvatio | kupac otkazuje | **nije sukob**: prihvaćena porudžbina sme da se otkaže, otkazivanje prolazi |
| proizvođač počeo pripremu, poslao ili isporučio | kupac otkazuje | **sukob**: otkazivanje se odbija (409 `cancellation_not_allowed`), roba je već spremljena |
| kupac otkazao | proizvođač prihvata ili priprema | **sukob**: izmena proizvođača se odbija (409 `transition_not_allowed`), porudžbina ostaje otkazana |
| kupac otkazao sa jednog telefona | isti kupac otkazuje sa drugog | **ista namera**: 200 i zatečeno stanje |
| proizvođač otkazao | kupac otkazuje | **ista namera**: 200, ostaje zabeleženo da je otkazao proizvođač |
| proizvođač prihvatio u jednom prozoru | prihvata i u drugom | **ista namera**: 200, ostaje prvo vreme prihvatanja |

Ista namera nema drugi efekat: zaliha se vraća samo jednom. Uz odbijanje server
šalje stanje zbog kog je odbio, pa aplikacija od njega pravi razlog za korisnika.
Pravo na izmenu se proverava pre namere: kupac ne može da „prihvati“ ni već
prihvaćenu porudžbinu.

**Odbačeno:**

- *Poslednja izmena važi*: kupac bi, kada mu se vrati signal, otkazao porudžbinu
  koju je proizvođač već spakovao ili poslao.
- *Korisnik bira*: izbor bi morao da sačeka da obe strane budu na mreži, a
  proizvođač za to vreme ne zna da li da priprema robu.

Testovi: `apps/server/test/conflict_test.dart`.

## Šta biva sa odbijenom operacijom na telefonu

- Izlazi iz slanja i **ne šalje se ponovo**. U istoj transakciji se zapisuju razlog
  i stanje porudžbine zbog kog je server odbio, pa kupac nikada ne vidi
  „Otkazana“ za porudžbinu koja se priprema.
- Razlog ostaje u lokalnoj bazi (`Outbox.problem`) **dok ga kupac ne pročita**:
  preživi gašenje aplikacije, rad bez mreže i odjavu. Vidi ga samo kupac koji je
  otkazao, ne i drugi kupac na istom telefonu.
- Čuva se u obliku ugovora (kôd i podaci pravila), a poruka se pravi pri
  prikazu. Odbačeno: čuvanje gotove poruke, jer se iz nje ne vidi u kom je stanju
  porudžbina, a tekst ne bi pratio novu verziju aplikacije.

**Gde kupac vidi odbijanje i šta može dalje.** Poruka stoji iznad navigacije na
svakom ekranu, i posle novog pokretanja aplikacije, dok kupac ne pritisne
„U redu“. Kaže koja porudžbina nije otkazana, zašto i kom proizvođaču da se javi,
a „Otvori porudžbinu“ vodi na njen detalj. Odbačeno: kratka poruka koja sama
nestane, jer odbijanje često stigne kada kupac ne gleda u telefon.

**Proizvođač** radi samo uz mrežu, pa razlog vidi odmah posle pokušaja izmene
(„Kupac je otkazao ovu porudžbinu…“). Backoffice, kao i telefon, pita server na
svakih 30 s, pa posle sinhronizacije svi prikazuju isto stanje.

Testovi: `apps/mobile/test/offline_test.dart`, grupa „odbijeno otkazivanje“, i
`apps/mobile/test/rejected_cancellations_test.dart`.

## Odjava i neposlate operacije (stavka 4)

**Odjava čeka.** Neposlato otkazivanje ostaje na telefonu (tabela `Outbox` se ne
briše pri odjavi) i šalje se kada se isti kupac ponovo prijavi. Operacija nosi
`buyerId`, pa je drugi kupac na istom telefonu ne vidi i ne šalje u svoje ime.

- Odjava dok nešto čeka slanje: dijalog kaže koliko otkazivanja nije stiglo i
  šta će biti s njima; kupac bira „Ostani prijavljen“ ili „Odjavi se“.
- Prijava istekla: nema dijaloga, pa poruka na ekranu za prijavu kaže da je
  otkazivanje sačuvano.

Odbačeno:

- *Odjava šalje sve pre odjave*: bez mreže ne može, pa bi odjava čekala ili pukla.
- *Odjava pita da li da obriše*: kupac bi slučajno izgubio otkazivanje, a
  proizvođač bi spremio robu koju niko neće preuzeti.

## Koje greške korisnik vidi, a koje red rešava sam (stavka 4)

| Greška | Ko je rešava | Šta kupac vidi |
|---|---|---|
| Nema veze, server ne odgovara, 5xx | red sam, pri sledećem osvežavanju | traka „Van mreže“ ili „Server ne radi“ i „Čeka slanje“ na porudžbini |
| 409 „još se obrađuje“ | red sam | „Čeka slanje“ |
| Prijava istekla | red čeka istog kupca | ekran za prijavu, uz poruku da je otkazivanje sačuvano |
| Server odbio otkazivanje | kupac | poruka iznad navigacije: koja porudžbina, zašto i kome da se javi |

Testovi: `apps/mobile/test/offline_test.dart` („neposlato otkazivanje preživi
odjavu…“) i `apps/mobile/test/outbox_test.dart`.