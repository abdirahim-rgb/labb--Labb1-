# Labb 2 – Filmuthyrning (DT139G)

Databasen beskriver butiker, medlemmar, filmer, uthyrningar, reservationer och betyg.
Relationsmodellen har 12 tabeller. SQL är avsett för MariaDB 10.4.32 i XAMPP.

## Innehåll

| Fil | Innehåll |
|---|---|
| [basrelationer.md](basrelationer.md) | Tabeller, primärnycklar och främmande nycklar |
| [er-diagram/ER-filmuthyrning.drawio](er-diagram/ER-filmuthyrning.drawio) | Korrigerad kopia av ER-diagrammet från labb 1 |
| [sql/create_tables.sql](sql/create_tables.sql) | De 12 tabellerna, nycklar och CHECK |
| [sql/insert_data.sql](sql/insert_data.sql) | 108 fiktiva datarader |
| [sql/queries.sql](sql/queries.sql) | 13 numrerade frågor och två vyer |
| [sql/update_data.sql](sql/update_data.sql) | Registrera återlämning och återställ med ROLLBACK |
| [sql/constraints.sql](sql/constraints.sql) | Kontroller mellan tabeller: nio triggers och tre procedurer |
| [sql/rule_tests.sql](sql/rule_tests.sql) | 45 kontroller med sammanfattningen OK/FEL |
| [sql/events.sql](sql/events.sql) | Daglig rensning av utgångna, otillgängliga reservationer |
| [dokumentation/antaganden.md](dokumentation/antaganden.md) | Designbeslut, motiveringar och avgränsningar |
| [dokumentation/testprotokoll.md](dokumentation/testprotokoll.md) | Genomförda kontroller och återstående lokal verifiering |
| [dokumentation/muntlig_ovning.md](dokumentation/muntlig_ovning.md) | Stöd inför den muntliga redovisningen |

## Körning

För en helt ny, tom databas: kör `create_tables.sql`, `insert_data.sql`, `queries.sql`,
`constraints.sql`, `rule_tests.sql` och sist `events.sql`, i den ordningen.

För den befintliga labbdatabasen: kör endast de nya filerna `constraints.sql`,
`rule_tests.sql` och `events.sql`. Tabeller och testdata ska inte läsas in igen.

Kör varje fil som ett helt block i phpMyAdmins SQL-flik eller importera filen
via Importera. Filen `rule_tests.sql` ska ge **45 tester, 45 OK, 0 FEL** med
ursprunglig testdata. Den provar avsiktligt otillåtna ändringar och fångar deras fel.
Provrader och ändrade värden återställs med ROLLBACK. AUTO_INCREMENT kan ändå
förbruka nummer, vilket är normalt.

`events.sql` ska visa **ON** för schemaläggaren och **ENABLED** för eventet.
MariaDB måste vara igång för att eventet ska köras. `SET GLOBAL event_scheduler=ON`
gäller den aktuella serverkörningen. För aktivering även efter omstart läggs
`event_scheduler=ON` under `[mysqld]` i XAMPP:s MySQL-konfiguration `my.ini`.
Inställningen aktiverar serverns schemaläggare, även för andra aktiverade event.

## Var finns labbkraven?

Varje numrerad SQL-fråga i `queries.sql` föregås av en svensk beskrivning.

| Krav i labb 2 | Plats |
|---|---|
| Basrelationer med PK/FK | basrelationer.md |
| Implementering i SQL | create_tables.sql |
| Fiktiv testdata | insert_data.sql |
| Olikhet `!=` | queries.sql, fråga 1 |
| `LIKE` på text | Fråga 2 |
| DATE och `BETWEEN` | Fråga 3 |
| `IN` | Fråga 4 |
| `INNER JOIN` | Fråga 5, även flera andra |
| `LEFT OUTER JOIN` | Fråga 6 |
| `GROUP BY` och gruppfunktion | Fråga 6 med COUNT |
| `GROUP BY` och `HAVING` | Fråga 7 |
| Underfråga | Fråga 8 med AVG |
| `ORDER BY` | Resultatfrågorna i queries.sql |
| Vy | Fråga 11 och 12; används tillsammans i fråga 13 |
| CHECK för en kolumn | Bland annat betyg 1–5 i create_tables.sql |
| DELETE eller UPDATE | update_data.sql; även rensningsproceduren använder DELETE |
| Dokumenterade designbeslut | dokumentation/antaganden.md |
| Minst tre meningsfulla commits | Git-historiken; se testprotokollet för verifierade lokala commits |

Filnamnen och testupplägget är valda för att organisera arbetet. Labbinstruktionen
föreskriver inte just dessa filnamn eller att varje kontroll måste vara en trigger.

## Tabellernas viktigaste kopplingar

| Koppling | Hur den lagras |
|---|---|
| En butik har flera medlemmar och anställda | butiksnummer är FK i Medlem och Anställd |
| En medlem kan göra flera uthyrningar | medlemsnummer är FK i Uthyrning |
| En film kan hyras flera gånger | filmnummer är FK i Uthyrning |
| Film och genre är M:N | FilmGenre har PK (filmnummer, genreID) |
| Personer medverkar i filmer med olika roller | Medverkan har PK (filmnummer, filmpersonalID, filmroll) |
| Butiker erbjuder olika filmer | Butiksfilm har PK (butiksnummer, filmnummer) |
| En medlem kan reservera olika filmer | Reservation har eget ID och FK till Medlem och Film |
| En uthyrning kan ha högst ett betyg | Betyg.uthyrningsID är både FK och UNIQUE |

`v_filmstatus` räknar lediga kopior som totalt antal kopior minus pågående
uthyrningar. `v_medelbetyg` räknar betyg per film och butik. De räknar när de läses.
En vy visar resultat; reglerna i `constraints.sql` kontrollerar skrivningar.

## Underlag

- Labb 1: [Laboration1_DT076G_DT139G.pdf](../../Labb1/instruktion/Laboration1_DT076G_DT139G.pdf).
- Labb 2: [Laboration2_DT139G.pdf](../instruktion/DT139G/Laboration2_DT139G.pdf).
- [MariaDB: Trigger Overview](https://mariadb.com/docs/server/server-usage/triggers-events/triggers/trigger-overview).
- [MariaDB: CREATE EVENT](https://mariadb.com/docs/server/reference/sql-statements/data-definition/create/create-event).
- [MariaDB: Events Overview](https://mariadb.com/docs/server/server-usage/triggers-events/event-scheduler/events).

