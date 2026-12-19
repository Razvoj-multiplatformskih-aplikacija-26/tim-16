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
  24 h, ponovljeno otkazivanje i dalje nema dupli efekat: server ga odbije
  jer je porudžbina već otkazana.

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
| Server odbije pravilom (422) | proizvođač je u međuvremenu poslao porudžbinu | izlazi iz reda, ne šalje se ponovo; razlog se čuva za kupca; porudžbina se vraća na stanje sa servera |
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