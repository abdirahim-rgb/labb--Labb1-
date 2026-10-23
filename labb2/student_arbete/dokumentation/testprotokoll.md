# Testprotokoll – 18 oktober 2026

## Resultat och avgränsning

**45 av 45 regel- och resultatkontroller passerade** i en lokal testkopia med
MariaDB 10.11.14. Databasen byggdes från de befintliga create_tables.sql,
insert_data.sql och queries.sql. Kompletteringen använder syntax som finns
i målmiljön MariaDB 10.4.32. Körningen av de nya filerna i studentens XAMPP
återstår tills resultatet nedan har fyllts i.

De 13 resultatfrågorna i queries.sql har också körts i MariaDB-kopian.
Förväntat antal rader var 3, 3, 4, 3, 7, 7, 3, 2, 2, 3, 14, 14 och 14.
Samtliga radantal stämde. Nyckelresultaten för bland annat medlemsantal,
HAVING, löneunderfrågan och filmstatus kontrollerades också.

Testkopian körde MariaDB-motorn i bootstrap-läge utan en vanlig serveranslutning.
Det stöder testernas SQL men inte installation/körning av Event Scheduler.
Rensningsprocedurens funktion är testad; schemaläggningen i events.sql ska
verifieras i den vanliga XAMPP-servern. Påståendet 45/45 omfattar därför inte
automatisk körning av eventet.

## Regeltester

Ett test med otillåtna data är OK när databasen ger det förväntade felet.
Tillåtna ändringar måste också lyckas. Provrader och ändringar återställs.

| Nr | Kontroll | Resultat i testkopian |
|---|---|---|
| 1 | PK stoppar dubbelt butiksnummer | OK |
| 2 | FK kräver en befintlig butik | OK |
| 3 | UNIQUE stoppar två betyg på samma uthyrning | OK |
| 4 | CHECK stoppar betyg 8 | OK |
| 5 | CHECK stoppar negativt kopieantal | OK |
| 6 | CHECK stoppar negativt pris | OK |
| 7 | CHECK stoppar planerat datum före uthyrning | OK |
| 8 | CHECK stoppar faktisk återlämning före uthyrning | OK |
| 9 | NOT NULL kräver en filmtitel | OK |
| 10 | Uthyrning kräver film i medlemsbutiken | OK |
| 11 | Uthyrning stoppas när alla kopior är uthyrda | OK |
| 12 | Reservation stoppas för en tillgänglig film | OK |
| 13 | Reservation kräver film i medlemsbutiken | OK |
| 14 | Betyg stoppas före återlämning | OK |
| 15 | Betygsdatum får inte ligga före återlämningen | OK |
| 16 | Ändring av ett betyg kontrolleras också | OK |
| 17 | Byte av medlemsbutik stoppas | OK |
| 18 | Lager får inte bli mindre än pågående lån | OK |
| 19 | Använd lagerpost får inte tas bort | OK |
| 20 | Betygsatt uthyrning får inte återöppnas | OK |
| 21 | Uthyrningens film får inte bytas i efterhand | OK |
| 22 | Reservationens medlem får inte bytas | OK |
| 23 | Ny uthyrning tillåts när kopia finns | OK |
| 24 | Reservation av otillgänglig film tillåts | OK |
| 25 | Betyg efter återlämning tillåts | OK |
| 26 | Ett giltigt betyg kan ändras | OK |
| 27 | Samma person kan ha ytterligare en filmroll | OK |
| 28 | Samma film-person-roll får inte dubbleras | OK |
| 29 | Antalet kopior får ökas | OK |
| 30 | Medlemmens namn får ändras | OK |
| 31 | Återlämning ger 0 uthyrda och 1 ledig | OK |
| 32 | ROLLBACK återställer 1 uthyrd och 0 lediga | OK |
| 33 | Sista önskade datum gäller hela dagen | OK |
| 34 | Utgången otillgänglig reservation tas bort | OK |
| 35 | Rensningstestet återställer fyra reservationer | OK |
| 36 | Rensning behåller reservation för tillgänglig film | OK |
| 37 | Ingen butik har fler lån än kopior | OK |
| 38 | Alla uthyrningar avser erbjuden film | OK |
| 39 | Alla reservationer avser erbjuden film | OK |
| 40 | Alla betyg gäller återlämnade lån | OK |
| 41 | Varje film har minst en genre | OK |
| 42 | LEFT JOIN visar Erik med noll uthyrningar | OK |
| 43 | Vyerna har fjorton kombinationer | OK |
| 44 | Nattågets medelbetyg skiljer sig mellan butiker | OK |
| 45 | Film utan betyg har NULL i medelbetyg | OK |

## Tidigare verifierat i studentens XAMPP

- MariaDB 10.4.32 fungerar.
- Alla 12 grundtabeller och 108 testdatarader har visats.
- Fråga 13 gav rätt värden i samtliga 14 butik–film-kombinationer.
- UPDATE-testet gav 0 uthyrda/1 ledig efter återlämning av uthyrning 104.
- ROLLBACK återställde resultatet till 1 uthyrd/0 lediga.

## Slutkontroll i studentens miljö

Fyll i efter faktisk körning. Tom ruta betyder ännu inte verifierat.

- [ ] constraints.sql: 9 verksamhetstriggers och 3 verksamhetsprocedurer.
- [ ] rule_tests.sql: 45 tester, 45 OK, 0 FEL.
- [ ] events.sql: schemalaggare = ON och eventstatus = ENABLED.
- [ ] event_scheduler=ON finns under [mysqld] i my.ini, om automatiken ska bestå efter omstart.
- [ ] Diagramkopian öppnas korrekt i draw.io/VS Code.
- [ ] update_data.sql och de nya filerna är sparade i projektmappen.
- [ ] Ny commit och git push origin main har lyckats.
- [ ] GitHub visar både de tidigare labbcommitsen och kompletteringen.

Datum och resultat från lokal körning: **fylls i efter körningen**.
Ny commit: **fylls i efter commit**.
Push: **fylls i efter bekräftad uppladdning**.

## Verifierade lokala commits sedan tidigare

| Commit | Innehåll |
|---|---|
| fdbb5b4 | Basrelationer med primärnycklar och främmande nycklar |
| 24ba599 | Tolv tabeller med nycklar och CHECK |
| 796795f | Testdata och SQL-frågor med vyer |

Kontroll av GitHub den 18 oktober 2026 visade fortfarande 080424f på main.
De ovanstående labb 2-commitsen hade alltså ännu inte laddats upp då.

Muntlig förståelse bedöms separat. Kontrollfrågorna om WHERE och vyernas
omberäkning tas upp i den planerade redovisningsövningen.
