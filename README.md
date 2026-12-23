# Svežko — Platforma za domaće proizvode

Svežko je multiplatformska aplikacija za prodaju lokalnih poljoprivrednih i domaćih proizvoda koja povezuje lokalne proizvođače sa kupcima. Proizvođači objavljuju proizvode, određuju cene i dostupne količine, obrađuju porudžbine i organizuju isporuku, dok kupci pretražuju ponudu, poručuju proizvode i prate status svojih porudžbina.

Cilj aplikacije je da olakša prodaju domaćih proizvoda, omogući kupcima jednostavan pristup lokalnoj ponudi i unapredi saradnju između kupaca i proizvođača.


## Tim

| Ime i prezime | Broj indeksa | GitHub nalog |
|---|---|---|
| Sava Arsenijević | 79/24/SI | [@egkngm](https://github.com/egkngm) |
| Mateja Matić | 103/24/SI | [@mmatic161](https://github.com/mmatic161) |

## Zahtevi za temu

### 1. Uloge

Sistem koriste kupci i proizvođači, sa različitim ovlašćenjima.

- **Kupac** pregleda javnu ponudu, pretražuje proizvode, dodaje ih u korpu, kreira porudžbine i prati njihov status.
- **Proizvođač** objavljuje i uređuje svoje proizvode, određuje cene i dostupne količine, obrađuje porudžbine i upravlja pripremom i isporukom.

Kupac može da upravlja svojim porudžbinama, ali ne može da menja proizvode i cene drugih proizvođača. Proizvođač može da upravlja samo svojim proizvodima i porudžbinama koje pripadaju njegovoj ponudi.

### 2. Stanja

Porudžbina prolazi kroz više stanja tokom svog životnog ciklusa:

- **Na čekanju (`Pending`)** — kupac je kreirao porudžbinu, a proizvođač još nije odlučio da li može da je prihvati.
- **Prihvaćena (`Accepted`)** — proizvođač je prihvatio porudžbinu.
- **U pripremi (`Preparing`)** — proizvodi se pripremaju za isporuku ili preuzimanje.
- **Poslata (`Shipped`)** — porudžbina je predata dostavljaču ili je otpremljena.
- **Isporučena (`Delivered`)** — isporuka je završena.
- **Otkazana (`Cancelled`)** — porudžbina je otkazana u skladu sa pravilima sistema.

Promene stanja odvijaju se prema unapred definisanim pravilima. Na primer, isporučena porudžbina ne može ponovo da pređe u stanje „Na čekanju“.

### 3. Pravila

Sistem primenjuje poslovna pravila koja određuju koje operacije su dozvoljene:

- Cena proizvoda mora biti u dozvoljenom opsegu.
- Dostupna količina proizvoda ne može biti negativna.
- Kupac ne može da poruči veću količinu proizvoda od one koja je dostupna.
- Proizvođač može da menja samo svoje proizvode i da obrađuje porudžbine koje pripadaju njegovoj ponudi.
- Porudžbina može da pređe u novo stanje samo ako je taj prelaz dozvoljen.
- Otkazivanje porudžbine dozvoljeno je samo u stanjima u kojima poslovna pravila to dopuštaju.
- Prilikom obrade porudžbine potrebno je proveriti da li su cena i raspoloživa količina proizvoda i dalje važeće.

Kada više kupaca istovremeno pokuša da poruči iste proizvode, server mora da proveri raspoložive količine i obezbedi da ne dođe do prodaje veće količine od stvarno dostupne.

Na primer, ako je ostao samo jedan komad proizvoda, a dva kupca istovremeno pokušaju da ga kupe, sistem ne sme da potvrdi obe porudžbine ako bi time prekoračio raspoloživu zalihu.

**Obrazloženje:** Poslovna pravila ograničavaju dozvoljene operacije i obezbeđuju doslednost podataka. Pošto više korisnika može istovremeno da menja stanje zaliha, server mora da izvrši konačnu proveru pre potvrde porudžbine.

### 4. Rad bez mreže

Mobilna aplikacija omogućava kupcu da određene podatke koristi i menja bez internet konekcije.

Kupac može da pregleda lokalno sačuvane podatke o proizvodima, sačuva proizvode u omiljene i privremeno izmeni sadržaj korpe. Lokalne izmene ostaju dostupne nakon zatvaranja i ponovnog pokretanja aplikacije.

Kada se internet konekcija ponovo uspostavi, aplikacija može da sinhronizuje lokalne podatke sa serverom.

Pre potvrde porudžbine server ponovo proverava aktuelne cene i raspoložive količine proizvoda.

**Obrazloženje:** Lokalno čuvanje podataka omogućava korišćenje određenih funkcionalnosti bez mreže. Konačna potvrda kupovine ipak zahteva proveru servera kako bi se izbegle porudžbine zasnovane na zastarelim informacijama.

### 5. Posao za osoblje

Proizvođači imaju interfejs prilagođen radu na većem ekranu, kao što su računar ili tablet.

Interfejs omogućava:

- Pregled, dodavanje i uređivanje proizvoda.
- Upravljanje cenama i zalihama.
- Pretragu, filtriranje i sortiranje proizvoda.
- Pregled porudžbina prema statusu i datumu.
- Brzo pronalaženje porudžbina koje čekaju obradu.
- Ažuriranje statusa porudžbina.
- Organizovanje pripreme, preuzimanja i isporuke.
- Pregled istorije završenih i otkazanih porudžbina.

Na primer, proizvođač koji svakodnevno obrađuje veliki broj porudžbina može da koristi tabelarni prikaz i filtere kako bi brzo pronašao porudžbine koje zahtevaju obradu.

**Obrazloženje:** Upravljanje velikim brojem proizvoda, zaliha i porudžbina predstavlja operativni posao koji je praktičnije obavljati na većem ekranu, uz naprednu pretragu i pregled podataka.

### 6. Javni sadržaj

Deo aplikacije dostupan je bez prijave i omogućava posetiocima da pregledaju proizvode i proizvođače.

Javni sadržaj obuhvata:

- Nazive, opise i fotografije proizvoda.
- Cene i javno prikazanu raspoloživost proizvoda.
- Kategorije proizvoda, kao što su voće, povrće, mlečni proizvodi, med i zimnica.
- Informacije o lokalnim proizvođačima.
- Mesto proizvodnje i način preuzimanja ili isporuke, kada su ti podaci dostupni.
- Pojedinačne stranice proizvoda i proizvođača sa jedinstvenim URL adresama.

Posetioci mogu da pretražuju ponudu i pregledaju proizvode bez kreiranja naloga. Za kreiranje porudžbine i pristup ličnim podacima potrebno je prijaviti se.

Javne stranice biće organizovane tako da pretraživači mogu da pronađu i indeksiraju proizvode i proizvođače, čime se povećava vidljivost lokalne ponude na internetu.

**Obrazloženje:** Javni sadržaj omogućava potencijalnim kupcima da otkriju proizvode i proizvođače pre registracije, dok indeksiranje stranica može da doprinese vidljivosti lokalnih proizvoda na internetu.

## Delovi sistema

| Deo | Korisnici | Tehnologija | Platforme |
|---|---|---|---|
| Mobilna aplikacija | Kupci | Flutter | Android |
| Backoffice aplikacija | Proizvođači | Flutter | Windows, veb |
| Javni veb | Svi posetioci | Jaspr | Pregledač |
| Server | Ostali delovi sistema | Relic, PostgreSQL | Linux |
| Domenski paket | Svi delovi sistema | Dart | Sve |

Svi delovi sistema koriste zajednički domenski paket, koji sadrži modele i poslovna pravila. Server čuva podatke i ponovo proverava poslovna pravila prilikom obrade zahteva.

## Ugovor između klijenata i servera

Zahtevi, odgovori i greške su opisani jednim paketom, [`packages/contract`](packages/contract),
koji ne uvozi domen, Flutter ni `dart:io`. Prevod između ugovora i domena (i za
greške) je na jednom mestu, u [`packages/mapping`](packages/mapping); koriste ga
server i oba klijenta (`HttpShopRepository` u `packages/blocs`).

Pokretanje klijenata sa pravim serverom (`docker compose up --build`):

```
flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080          # apps/mobile, Android emulator
flutter run -d windows --dart-define=SERVER_URL=http://localhost:8080   # apps/backoffice
```



**Stara verzija aplikacije:** u `.env` postavi `NOVO_PRAVILO_NAJVISE_PO_STAVCI=1`
i ponovo pokreni server. Server tada odbija stavku veću od 1 kodom koji
aplikacija ne poznaje; aplikacija ne pada i pokazuje opštu poruku bez tehničkog
teksta, a podaci se osveže.

## Rad bez mreže (KT3)

### Koji klijent radi bez mreže i zašto

Bez mreže radi **mobilna aplikacija kupca** (Android).

**Čiji posao staje bez mreže i koliko dugo.** Kupac Svežka poručuje od lokalnih
proizvođača, pa porudžbinu najčešće preuzima tamo gde se proizvodi: na gazdinstvu,
pčelinjaku ili tezgi na pijaci, ili čeka dostavu na adresi van grada. Upravo na tim
mestima signal je slab ili ga nema, i to traje koliko i sam odlazak po robu:
od pola sata do nekoliko sati, a na putu do sela i ceo dan. Bez podataka kupac
na licu mesta ne zna šta je poručio, koliko treba da plati ni u kom je stanju
porudžbina.

**Šta kupac tada mora da vidi i uradi.** Mora da otvori svoje porudžbine i detalj
porudžbine: stavke, količine, ukupnu cenu, način preuzimanja i adresu, proizvođača
i poslednje poznato stanje („Prihvaćena“, „Poslata“…). Na tome se zasniva primopredaja
i plaćanje pri preuzimanju. Uz to mora jasno da vidi da su podaci od pre
(npr. „Van mreže · prikazani su podaci od danas u 08:10“), jer je proizvođač
u međuvremenu možda promenio stanje porudžbine.

**Koliko uređaja menja iste podatke.** Porudžbinu menjaju dve strane: kupac sa
svog telefona (otkazivanje) i proizvođač iz backoffice-a (prihvatanje, priprema,
slanje, isporuka, otkazivanje). Zalihu proizvoda menjaju svi kupci istovremeno,
kroz server.

**Zašto nije izabran backoffice.** Proizvođač u backoffice-u odlučuje o porudžbinama
nad zalihom, a zalihu dele svi kupci. Prihvatanje porudžbine bez mreže bi se oslanjalo
na zastarelu zalihu, a o poslednjem komadu po našem pravilu odlučuje samo server
(odeljak „Pravila“ gore). Rad proizvođača zato ima smisla samo uz vezu sa serverom.
Kupcu se bez mreže ne menja ništa što deli sa drugima, a potrebni su mu
samo njegovi podaci.

Da je izabran backoffice, lokalna baza i `LocalFirstShopFeed` bi prešli iz
`apps/mobile/lib/data` u `apps/backoffice/lib/data` (samo za desktop, kao uslovni
import pored veb verzije). `SessionGate` u backoffice-u bi dao `ShopBloc`-u taj izvor,
a mobilna bi se vratila na `OnlineShopFeed`. Zajednički paket (`ShopFeed`, `ShopBloc`)
se ne bi menjao.

### Ekrani

| Ekran | Bez mreže | Izvor podataka |
|---|---|---|
| Moje porudžbine | da | lokalna baza |
| Detalj porudžbine | da | lokalna baza |
| Ponuda i detalj proizvoda | da, samo za čitanje | lokalna baza (cene i zalihe od poslednjeg osvežavanja) |
| Nova porudžbina | **ne, namerno** | server: cenu i zalihu proverava server u trenutku potvrde |
| Prijava | ne | server; posle prijave aplikacija se otvara i bez mreže |
| Backoffice (Windows i pregledač) | ne | server |

Ekrani čitaju samo iz lokalne baze, kroz tok (`ShopFeed.watch`). Odgovor servera se
upisuje u bazu (`LocalFirstShopFeed.refresh`, `keepOrder` posle akcije), a ekran promenu
dobija iz toka. Traka iznad donje navigacije stalno pokazuje stanje veze („Na mreži“,
„Van mreže“, „Server ne radi“) i vreme poslednjeg uspešnog osvežavanja. Kada osvežavanje
ne uspe, podaci ostaju na ekranu uz razlog i dugme „Pokušaj ponovo“. Aplikacija sama
pita server na svakih 30 sekundi i pri povlačenju liste porudžbina nadole.

### Šta se čuva na telefonu

SQLite baza (paket `drift`, [`apps/mobile/lib/data/local`](apps/mobile/lib/data/local))
čuva tačno ono što je server poslednji put poslao, u obliku ugovora (JSON iz
`packages/contract`):

- sve porudžbine prijavljenog kupca (server šalje samo njegove);
- celu javnu ponudu i proizvođače (ponuda je mala, pa se ne bira deo unapred);
- vreme poslednjeg uspešnog osvežavanja;
- prijavljenog kupca (id, ime, uloga), da bi se aplikacija bez mreže otvorila sa njim.

Lozinka se ne čuva. Token prijave je u bezbednom skladištu platforme (Android Keystore).
Podaci važe dok traje prijava: na serveru je to `SESSION_TTL_MINUTES` (podrazumevano 8 sati).

### Šta se briše i kada

| Događaj | Šta se dešava na telefonu |
|---|---|
| Odjava uz mrežu | brišu se token, ponuda, porudžbine i ko je prijavljen; **neposlata otkazivanja ostaju** u redu |
| Odjava bez mreže | isto; ekran za prijavu kaže da su porudžbine i ponuda obrisane, a da se neposlata otkazivanja šalju pri sledećoj prijavi |
| Odjava dok otkazivanje čeka slanje | pre odjave dijalog: „Otkazivanje još nije poslato… šalje se kada se ponovo prijavite“; kupac bira „Ostani prijavljen“ ili „Odjavi se“ |
| Prijava istekla (server vrati 401) | brišu se podaci prijave, red ostaje; poruka „Prijava je istekla…“ kaže i da je otkazivanje sačuvano |
| Prijava drugog kupca na istom telefonu | podaci prethodnog se brišu; drugi kupac **ne vidi i ne šalje** otkazivanja prethodnog |
| Prethodni kupac se ponovo prijavi | njegova otkazivanja odlaze na server pri prvom osvežavanju |
| Odgovor servera stigne posle odjave | ne upisuje se |

### Kako se proverava rad bez mreže

1. `docker compose up --build`, pa u `apps/mobile`: `flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080` (Android emulator).
2. Prijava kao `kupac1` / `svezko-demo`; traka pokazuje „Na mreži · osveženo danas u …“.
3. **Prekid veze:** avionski režim na emulatoru ili `docker compose stop server`. U roku od 30 s
   (ili odmah, povlačenjem liste nadole) traka pokazuje „Van mreže“ ili „Server ne radi“,
   a porudžbine i detalj porudžbine ostaju na ekranu.
4. **Gašenje i pokretanje bez mreže:** ugasi aplikaciju i pokreni je ponovo. Otvara se sa
   prijavljenim kupcem i poslednjim podacima.
5. **Povratak veze:** isključi avionski režim ili `docker compose start server`, pa „Pokušaj ponovo“.
6. **Odjava bez mreže i drugi korisnik:** bez mreže odjava sa ekrana Profil prikazuje poruku iz
   tabele gore. Uz mrežu se prijavi `kupac2`, koji vidi samo svoje porudžbine.
7. **Sukob kupca i proizvođača:** `kupac1` poruči „Med“ na telefonu, a `proizvodjac2` u
   backoffice-u prihvati porudžbinu. Osveži telefon, uključi avionski režim i otkaži porudžbinu:
   vidi se oznaka „Čeka slanje“. Proizvođač zatim porudžbinu prebaci u „U pripremi“. Po povratku veze telefon
   i backoffice prikazuju „U pripremi“, a kupac na svakom ekranu vidi zašto otkazivanje nije prošlo.
   Poruka ostaje i ako se aplikacija ugasi, dok kupac ne pritisne „U redu“.
8. **Ista namera:** isti kupac na dva telefona (emulatora) bez mreže otkaže istu porudžbinu. Po povratku
   veze oba prikazuju „Otkazana“, bez poruke o grešci, a zaliha se vraća samo jednom.

Testovi: `flutter test` u `apps/mobile` (lokalna baza, prijava bez mreže, odjava, traka) i
`dart test` u `packages/blocs`.

## Stanje projekta

Projekat predstavlja platformu za prodaju lokalnih poljoprivrednih i domaćih proizvoda. Detaljan opis domena, implementacija funkcionalnosti i prateća dokumentacija razvijaju se tokom semestra.

## Pokretanje iz čistog klona

    cp .env.example .env
    docker compose up --build          
    flutter pub get                    
    cd apps/mobile && flutter run      
    cd apps/backoffice && flutter run -d windows
    cd apps/backoffice && flutter run -d chrome --web-port 8081

Lažni podaci (kao u KT1): `flutter run --dart-define=FAKE=true`

## Demo nalozi (lozinka za sve: `svezko-demo`, iz DEMO_PASSWORD)

| Uloga | Korisničko ime | Aplikacija |
|---|---|---|
| Kupac | kupac1, kupac2 | mobilna |
| Proizvođač | proizvodjac1, proizvodjac2, proizvodjac9 | backoffice |


## Sinhronizacija

Pravila reda operacija, ponavljanja, ključa, sukoba i odbijanja: [docs/sinhronizacija.md](docs/sinhronizacija.md).


## Sopstveni plugin: podsetnik za preuzimanje (stavka 5)

Kupac koji porudžbinu preuzima na gazdinstvu na detalju porudžbine pritisne
„Dodaj u kalendar“, a telefon otvori kalendar sa popunjenim događajem:
kod kog proizvođača, šta preuzima i predlog vremena (sutra 10–11 h), koje kupac
menja pre čuvanja. Porudžbina u podacima nema vreme preuzimanja, pa ga telefon
ne izmišlja nego predlaže.

| Deo | Gde |
|---|---|
| Plugin paket (član workspace-a) | `plugins/pickup_calendar` |
| Veza Dart ↔ Kotlin, na jednom mestu (Pigeon) | `plugins/pickup_calendar/pigeons/calendar_api.dart` |
| Nativni kôd (Kotlin) | `plugins/pickup_calendar/android/src/main/kotlin/rs/svezko/pickup_calendar/PickupCalendarPlugin.kt` |
| Port u zajedničkom paketu | `packages/blocs/lib/src/repository/pickup_reminders.dart` |
| Adapter u aplikaciji | `apps/mobile/lib/data/calendar_pickup_reminders.dart` |
| Dugme | `apps/mobile/lib/widgets/pickup_reminder_button.dart` |

**Zašto kalendar preko Intent-a, a ne direktan upis:** plugin otvara kalendar
(`ACTION_INSERT`), a kupac sam čuva događaj, pa **dozvola nije potrebna**.
Odbačeno: direktan upis sa dozvolom `WRITE_CALENDAR`, jer traži više prava nego
što treba, a kupac ne vidi šta se upisuje.

**Šta kupac vidi kada mogućnost ne postoji:**

| Situacija | Poruka |
|---|---|
| iOS, veb, macOS, Windows, Linux (nema nativne implementacije) | „Podsetnik u kalendaru nije dostupan na ovom uređaju.“ |
| Android bez aplikacije za kalendar | „Na telefonu nema aplikacije za kalendar, pa podsetnik ne može da se doda.“ |

**Kako se proverava:** Android emulator sa slikom „Google Play“ i instaliranim
Google Calendar-om (prijavljen nalog). Kao `kupac1` otvorite `o-1001` ili
`o-1003` (preuzimanje) i pritisnite „Dodaj u kalendar“.

Ponovno generisanje veze posle izmene `pigeons/calendar_api.dart`:

    cd plugins/pickup_calendar
    dart run pigeon --input pigeons/calendar_api.dart

Testovi: `plugins/pickup_calendar/test/pickup_calendar_test.dart` (kanal) i
`apps/mobile/test/pickup_reminders_test.dart` (adapter i ekran bez implementacije).
