-- Labb 2, DT139G: fiktiv testdata till de 12 tabellerna.
-- Spara som labb2/student_arbete/sql/insert_data.sql.
-- Kör en gång efter create_tables.sql, när tabellerna fortfarande är tomma.
-- Testdata beskriver läget 2026-10-16. Namn och verksamhetsuppgifter är påhittade.

-- INSERT INTO anger tabell och kolumner; VALUES innehåller radens värden.
-- Text och datum omges av enkla citattecken. NULL skrivs utan citattecken.
-- Vi anger ID uttryckligen för att sambanden ska vara lätta att följa.
-- AUTO_INCREMENT kan ändå användas för nya rader senare.
-- Tabellerna fylls i beroendeordning: först det som andra rader hänvisar till.
-- Testdatan följer verksamhetsreglerna. Automatiska kontroller mellan tabeller
-- och beräknade vyer kompletteras i senare arbetsblock.

SET NAMES utf8mb4;
USE `filmuthyrning_labb2`;

-- Gruppera insättningarna i en transaktion och avsluta med COMMIT.
START TRANSACTION;

INSERT INTO `Butik`
    (`butiksnummer`, `namn`, `telefonnummer`, `gata`, `husnummer`, `postnummer`, `stad`)
VALUES
    (1, 'Centrum', '060-0000101', 'Testgatan', '12B', '85230', 'Sundsvall'),
    (2, 'Norr', '023-0000102', 'Exempelvägen', '8', '79130', 'Falun'),
    (3, 'Söder', '060-0000103', 'Övningsgatan', '4', '85460', 'Sundsvall');

INSERT INTO `Anställd`
    (`anställningsnummer`, `namn`, `lön`, `roll`, `butiksnummer`)
VALUES
    (101, 'Sara Lind', 42000.00, 'Chef', 1),
    (102, 'Omar Hassan', 28500.00, 'Säljare', 1),
    (103, 'Nora Berg', 39500.00, 'Chef', 2),
    (104, 'Eva Sjöberg', 32000.00, 'Ekonom', 2),
    (105, 'Erik Holm', 29000.00, 'Säljare', 3);

-- Medlem 34 har ännu ingen uthyrning. Det är användbart när vi testar LEFT JOIN.
INSERT INTO `Medlem`
    (`medlemsnummer`, `namn`, `adress`, `medlemskapets_startdatum`, `butiksnummer`)
VALUES
    (28, 'Ali Hassan', 'Exempelgatan 1, Sundsvall', '2025-03-01', 1),
    (29, 'Sara Andersson', 'Exempelgatan 2, Sundsvall', '2025-05-10', 1),
    (30, 'Omar Nilsson', 'Exempelgatan 3, Sundsvall', '2026-02-01', 1),
    (31, 'Lina Berg', 'Testvägen 1, Falun', '2025-08-20', 2),
    (32, 'Noah Ek', 'Testvägen 2, Falun', '2026-01-15', 2),
    (33, 'Maja Sjöberg', 'Övningsvägen 1, Sundsvall', '2026-09-01', 3),
    (34, 'Erik Lund', 'Övningsvägen 2, Sundsvall', '2026-09-15', 3);

INSERT INTO `Film` (`filmnummer`, `titel`, `filmlängd`)
VALUES
    (10, 'Nattåget', 110),
    (20, 'Sommaren vid sjön', 95),
    (30, 'Stjärnresan', 130),
    (40, 'Det sista brevet', 105),
    (50, 'Skratt i kvarteret', 90),
    (60, 'Den gömda kartan', 120),
    (70, 'Livet i skogen', 80),
    (80, 'Höstregn', 100);

-- Skräck har ännu ingen film; alla filmer har däremot minst en genre.
INSERT INTO `Genre` (`genreID`, `namn`)
VALUES
    (1, 'Drama'),
    (2, 'Komedi'),
    (3, 'Thriller'),
    (4, 'Science fiction'),
    (5, 'Äventyr'),
    (6, 'Dokumentär'),
    (7, 'Skräck');

INSERT INTO `Filmpersonal` (`filmpersonalID`, `namn`)
VALUES
    (1, 'Leila Berg'),
    (2, 'Erik Sand'),
    (3, 'Nora Lind'),
    (4, 'Samir Ek'),
    (5, 'Maja Holm'),
    (6, 'Elin Sjöberg'),
    (7, 'Robin Lund');

INSERT INTO `FilmGenre` (`filmnummer`, `genreID`)
VALUES
    (10, 1), (10, 3),
    (20, 1), (20, 2),
    (30, 4), (30, 5),
    (40, 1),
    (50, 2),
    (60, 3), (60, 5),
    (70, 6),
    (80, 1);

-- Leila har två roller i film 10. Film 10 har också två regissörer.
INSERT INTO `Medverkan` (`filmnummer`, `filmpersonalID`, `filmroll`)
VALUES
    (10, 1, 'Regissör'),
    (10, 1, 'Skådespelare'),
    (10, 2, 'Regissör'),
    (20, 3, 'Regissör'),
    (20, 4, 'Skådespelare'),
    (30, 2, 'Regissör'),
    (30, 5, 'Skådespelare'),
    (40, 1, 'Regissör'),
    (40, 3, 'Skådespelare'),
    (50, 4, 'Regissör'),
    (50, 4, 'Skådespelare'),
    (60, 6, 'Regissör'),
    (60, 5, 'Skådespelare'),
    (70, 6, 'Regissör'),
    (80, 3, 'Regissör'),
    (80, 2, 'Skådespelare');

-- Samma film kan ha olika pris, antal kopior och hylla i olika butiker.
INSERT INTO `Butiksfilm`
    (`butiksnummer`, `filmnummer`, `hyrpris`, `antal_kopior`, `hyllnamn`)
VALUES
    (1, 10, 39.00, 1, 'A1'),
    (1, 20, 35.00, 2, 'A2'),
    (1, 30, 45.00, 2, 'B1'),
    (1, 40, 35.00, 1, 'A3'),
    (1, 50, 29.00, 3, 'C1'),
    (1, 60, 39.00, 1, 'B2'),
    (2, 10, 45.00, 2, 'D1'),
    (2, 20, 39.00, 1, 'D2'),
    (2, 30, 49.00, 1, 'E1'),
    (2, 60, 42.00, 2, 'E2'),
    (2, 70, 25.00, 1, 'F1'),
    (3, 20, 32.00, 1, 'G1'),
    (3, 50, 25.00, 1, 'G2'),
    (3, 80, 30.00, 2, 'H1');

-- Ali (28) hyr film 10 vid två olika tillfällen: 101 och 102.
-- NULL i faktiskt_återlämningsdatum betyder att uthyrningen fortfarande pågår.
-- Uthyrning 106 och 204 är försenade och pågående den 2026-10-16.
-- Uthyrning 102 återlämnades för sent, men pågår inte längre.
-- Uthyrning 109 är återlämnad men har inget betyg.
INSERT INTO `Uthyrning`
    (`uthyrningsID`, `uthyrningsdatum`, `återlämningsdatum`,
     `faktiskt_återlämningsdatum`, `medlemsnummer`, `filmnummer`)
VALUES
    (101, '2026-09-01', '2026-09-05', '2026-09-04', 28, 10),
    (102, '2026-09-10', '2026-09-14', '2026-09-15', 28, 10),
    (103, '2026-10-01', '2026-10-05', '2026-10-04', 29, 10),
    (104, '2026-10-15', '2026-10-18', NULL, 30, 10),
    (105, '2026-09-20', '2026-09-23', '2026-09-22', 29, 20),
    (106, '2026-10-08', '2026-10-12', NULL, 28, 20),
    (107, '2026-10-14', '2026-10-18', NULL, 29, 20),
    (108, '2026-10-15', '2026-10-19', NULL, 28, 30),
    (109, '2026-10-12', '2026-10-16', '2026-10-16', 30, 40),
    (110, '2026-10-05', '2026-10-09', '2026-10-08', 29, 50),
    (201, '2026-09-03', '2026-09-07', '2026-09-06', 31, 10),
    (202, '2026-10-13', '2026-10-17', NULL, 32, 10),
    (203, '2026-10-14', '2026-10-18', NULL, 31, 20),
    (204, '2026-10-09', '2026-10-13', NULL, 32, 60),
    (205, '2026-09-12', '2026-09-16', '2026-09-16', 31, 30),
    (301, '2026-10-15', '2026-10-18', NULL, 33, 50),
    (302, '2026-10-01', '2026-10-04', '2026-10-04', 33, 20);

-- Alla dessa filmer är fullständigt uthyrda i medlemmens butik vid reservationen.
INSERT INTO `Reservation`
    (`reservationsID`, `registreringsdatum`, `senast_önskat_datum`, `medlemsnummer`, `filmnummer`)
VALUES
    (1, '2026-10-16', '2026-10-20', 29, 10),
    (2, '2026-10-16', '2026-10-22', 30, 20),
    (3, '2026-10-15', '2026-10-19', 32, 20),
    (4, '2026-10-16', '2026-10-21', 34, 50);

-- Betyg finns endast för återlämnade uthyrningar.
-- Ali kan betygsätta samma film efter både uthyrning 101 och 102.
-- Medelbetyget för film 10 blir 4 i butik 1 och 2 i butik 2.
-- Betyg 7 visar att det valfria betygsdatumet får saknas.
INSERT INTO `Betyg` (`betygsID`, `betygsvärde`, `betygsdatum`, `uthyrningsID`)
VALUES
    (1, 4, '2026-09-04', 101),
    (2, 5, '2026-09-15', 102),
    (3, 3, '2026-10-04', 103),
    (4, 5, '2026-09-22', 105),
    (5, 4, '2026-10-08', 110),
    (6, 2, '2026-09-06', 201),
    (7, 5, NULL, 205),
    (8, 3, '2026-10-04', 302);

COMMIT;

-- Kontroll: hur många rader finns i varje tabell?
-- Förväntat: 3, 5, 7, 8, 7, 7, 12, 16, 14, 17, 4, 8 (totalt 108 rader).
SELECT 'Butik' AS tabell, COUNT(*) AS antal_rader FROM `Butik`
UNION ALL SELECT 'Anställd', COUNT(*) FROM `Anställd`
UNION ALL SELECT 'Medlem', COUNT(*) FROM `Medlem`
UNION ALL SELECT 'Film', COUNT(*) FROM `Film`
UNION ALL SELECT 'Genre', COUNT(*) FROM `Genre`
UNION ALL SELECT 'Filmpersonal', COUNT(*) FROM `Filmpersonal`
UNION ALL SELECT 'FilmGenre', COUNT(*) FROM `FilmGenre`
UNION ALL SELECT 'Medverkan', COUNT(*) FROM `Medverkan`
UNION ALL SELECT 'Butiksfilm', COUNT(*) FROM `Butiksfilm`
UNION ALL SELECT 'Uthyrning', COUNT(*) FROM `Uthyrning`
UNION ALL SELECT 'Reservation', COUNT(*) FROM `Reservation`
UNION ALL SELECT 'Betyg', COUNT(*) FROM `Betyg`;
