-- Labb 2, DT139G: SQL-frågor och två vyer.
-- Spara som labb2/student_arbete/sql/queries.sql.
-- Kör efter create_tables.sql och den redan inlästa insert_data.sql.
-- Varje fråga står på svenska före motsvarande SQL, enligt labbinstruktionen.
-- De förväntade resultaten nedan gäller vår oförändrade testdata.
-- Filen kan köras igen: den läser tabellrader och skapar/ersätter sina två vyer.

-- Krav som behandlas här:
-- != (1), LIKE (2), DATE/BETWEEN (3), IN (4), INNER JOIN (5),
-- LEFT OUTER JOIN och GROUP BY/COUNT (6), GROUP BY/HAVING (7),
-- underfråga/AVG (8), ORDER BY (flera frågor) och VIEW (11-12).
-- CHECK finns i create_tables.sql. UPDATE/DELETE och regeltester tas nästa block.

-- Grundbegrepp:
-- SELECT: vilka kolumner ska visas? FROM: från vilken tabell?
-- WHERE: vilka rader ska väljas? ORDER BY: hur ska resultatet sorteras?
-- JOIN ... ON: koppla tabeller genom värden som hör ihop.
-- AS: ge en tabell ett kortnamn eller en resultatkolumn ett tydligare namn.
-- GROUP BY: dela upp rader i grupper. COUNT/AVG: räkna antal/medelvärde.
-- HAVING: välj grupper efter sammanräkningen.

SET NAMES utf8mb4;
USE `filmuthyrning_labb2`;

-- 1. Vilka anställda har en annan roll än Chef?
-- != betyder "inte lika med". Förväntat: Omar, Eva och Erik, totalt 3 rader.
SELECT `anställningsnummer`, `namn`, `roll`
FROM `Anställd`
WHERE `roll` != 'Chef'
ORDER BY `anställningsnummer`;

-- 2. Vilka filmtitlar börjar på S?
-- % betyder noll eller flera valfria tecken efter S.
-- Förväntat: Sommaren vid sjön, Stjärnresan och Skratt i kvarteret.
SELECT `filmnummer`, `titel`
FROM `Film`
WHERE `titel` LIKE 'S%'
ORDER BY `filmnummer`;

-- 3. Vilka medlemmar började sitt medlemskap under 2026?
-- BETWEEN inkluderar både startdatumet och slutdatumet.
-- Förväntat: medlemsnummer 30, 32, 33 och 34.
SELECT `medlemsnummer`, `namn`, `medlemskapets_startdatum`
FROM `Medlem`
WHERE `medlemskapets_startdatum` BETWEEN '2026-01-01' AND '2026-12-31'
ORDER BY `medlemsnummer`;

-- 4. Vad heter filmerna med filmnummer 10, 30 eller 50?
-- IN väljer värden som finns med i listan.
-- Förväntat: Nattåget, Stjärnresan och Skratt i kvarteret.
SELECT `filmnummer`, `titel`
FROM `Film`
WHERE `filmnummer` IN (10, 30, 50)
ORDER BY `filmnummer`;

-- 5. Vilken butik tillhör varje medlem?
-- m och b är kortnamn för tabellerna Medlem och Butik i just denna fråga.
-- ON kopplar medlemmens FK till butikens PK. Förväntat: 7 rader.
SELECT m.`medlemsnummer`, m.`namn` AS `medlem`, b.`namn` AS `butik`
FROM `Medlem` AS m
INNER JOIN `Butik` AS b ON b.`butiksnummer` = m.`butiksnummer`
ORDER BY m.`medlemsnummer`;

-- 6. Hur många uthyrningar har varje medlem gjort, även den som aldrig hyrt?
-- LEFT OUTER JOIN behåller alla medlemmar, också när ingen uthyrning matchar.
-- COUNT(u.uthyrningsID) räknar bara hittade uthyrningar, inte NULL.
-- COUNT(*) skulle även räkna raden för en medlem utan uthyrning och då ge 1.
-- Förväntat: 28:4, 29:4, 30:2, 31:3, 32:2, 33:2, 34:0.
SELECT m.`medlemsnummer`, m.`namn`,
       COUNT(u.`uthyrningsID`) AS `antal_uthyrningar`
FROM `Medlem` AS m
LEFT OUTER JOIN `Uthyrning` AS u ON u.`medlemsnummer` = m.`medlemsnummer`
GROUP BY m.`medlemsnummer`, m.`namn`
ORDER BY m.`medlemsnummer`;

-- 7. Vilka medlemmar har gjort minst tre uthyrningar?
-- HAVING väljer grupper utifrån antalet uthyrningar i varje grupp.
-- DESC sorterar störst först. Förväntat: Ali (4), Sara (4), Lina (3).
SELECT m.`medlemsnummer`, m.`namn`,
       COUNT(u.`uthyrningsID`) AS `antal_uthyrningar`
FROM `Medlem` AS m
INNER JOIN `Uthyrning` AS u ON u.`medlemsnummer` = m.`medlemsnummer`
GROUP BY m.`medlemsnummer`, m.`namn`
HAVING COUNT(u.`uthyrningsID`) >= 3
ORDER BY `antal_uthyrningar` DESC, m.`medlemsnummer`;

-- 8. Vilka anställda tjänar mer än genomsnittslönen för alla anställda?
-- Den inre SELECT-frågan beräknar först genomsnittet, 34200 kr.
-- Förväntat: Sara Lind (42000 kr) och Nora Berg (39500 kr).
SELECT `anställningsnummer`, `namn`, `lön`
FROM `Anställd`
WHERE `lön` > (SELECT AVG(`lön`) FROM `Anställd`)
ORDER BY `lön` DESC, `anställningsnummer`;

-- 9. Vilka pågående uthyrningar är försenade med 2026-10-16 som jämförelsedatum?
-- Vi väljer ett fast datum för att exemplet ska ge samma resultat nästa gång.
-- IS NULL betyder att ingen faktisk återlämning har registrerats.
-- Förväntat: uthyrning 106 (Ali) och 204 (Noah).
SELECT u.`uthyrningsID`, m.`namn` AS `medlem`, f.`titel`,
       u.`återlämningsdatum` AS `planerat_återlämningsdatum`
FROM `Uthyrning` AS u
INNER JOIN `Medlem` AS m ON m.`medlemsnummer` = u.`medlemsnummer`
INNER JOIN `Film` AS f ON f.`filmnummer` = u.`filmnummer`
WHERE u.`faktiskt_återlämningsdatum` IS NULL
  AND u.`återlämningsdatum` < '2026-10-16'
ORDER BY u.`uthyrningsID`;

-- 10. Vilka personer medverkar i Nattåget (filmnummer 10), och vilka roller har de?
-- Kopplingstabellen Medverkan binder samman Film och Filmpersonal.
-- Förväntat: Leila som regissör och skådespelare samt Erik som regissör.
SELECT f.`titel`, p.`namn`, mv.`filmroll`
FROM `Film` AS f
INNER JOIN `Medverkan` AS mv ON mv.`filmnummer` = f.`filmnummer`
INNER JOIN `Filmpersonal` AS p ON p.`filmpersonalID` = mv.`filmpersonalID`
WHERE f.`filmnummer` = 10
ORDER BY p.`filmpersonalID`, mv.`filmroll`;

-- 11. Hur många kopior av varje erbjuden film är uthyrda respektive lediga i varje butik?
-- En vy är en namngiven SELECT-fråga som kan användas som en tabell vid läsning.
-- Beräkningen görs från tabellernas aktuella innehåll när vyn används.
-- Vårt designval: medlemmen hyr i sin medlemsbutik och byter inte medlemsbutik.
-- Därför bestäms uthyrningens butik genom Medlem.butiksnummer.
-- Villkoret IS NULL ligger i ON så att filmer utan pågående uthyrningar behålls.
-- CAST(... AS SIGNED) låter beräkningen visa ett negativt tal om datan är felaktig.
-- Vyn visar tillgänglighet; den förhindrar inte i sig att för många kopior hyrs ut.
CREATE OR REPLACE VIEW `v_filmstatus` AS
SELECT bf.`butiksnummer`, b.`namn` AS `butik`,
       bf.`filmnummer`, f.`titel`, bf.`antal_kopior`,
       COUNT(u.`uthyrningsID`) AS `antal_uthyrda`,
       bf.`antal_kopior` - CAST(COUNT(u.`uthyrningsID`) AS SIGNED) AS `antal_lediga`
FROM `Butiksfilm` AS bf
INNER JOIN `Butik` AS b ON b.`butiksnummer` = bf.`butiksnummer`
INNER JOIN `Film` AS f ON f.`filmnummer` = bf.`filmnummer`
LEFT OUTER JOIN `Medlem` AS m ON m.`butiksnummer` = bf.`butiksnummer`
LEFT OUTER JOIN `Uthyrning` AS u
    ON u.`medlemsnummer` = m.`medlemsnummer`
   AND u.`filmnummer` = bf.`filmnummer`
   AND u.`faktiskt_återlämningsdatum` IS NULL
GROUP BY bf.`butiksnummer`, b.`namn`, bf.`filmnummer`, f.`titel`, bf.`antal_kopior`;

-- Visa tillgängligheten för varje film/butik från vyn. Förväntat: 14 rader.
SELECT `butiksnummer`, `butik`, `filmnummer`, `titel`,
       `antal_kopior`, `antal_uthyrda`, `antal_lediga`
FROM `v_filmstatus`
ORDER BY `butiksnummer`, `filmnummer`;

-- 12. Vilket medelbetyg har varje erbjuden film i respektive butik?
-- Betygen kopplas till uthyrningar, och uthyrningarnas medlemmar anger butiken.
-- LEFT OUTER JOIN behåller också filmer som saknar betyg.
-- Saknat medelbetyg är NULL. Det ska inte visas som ett påhittat betyg 0.
-- ROUND(..., 2) avrundar medelvärdet till två decimaler.
-- Vi räknar betyg och tillgänglighet i separata vyer, en rad per butik/film.
CREATE OR REPLACE VIEW `v_medelbetyg` AS
SELECT bf.`butiksnummer`, b.`namn` AS `butik`, bf.`filmnummer`, f.`titel`,
       COUNT(bg.`betygsID`) AS `antal_betyg`,
       ROUND(AVG(bg.`betygsvärde`), 2) AS `medelbetyg`
FROM `Butiksfilm` AS bf
INNER JOIN `Butik` AS b ON b.`butiksnummer` = bf.`butiksnummer`
INNER JOIN `Film` AS f ON f.`filmnummer` = bf.`filmnummer`
LEFT OUTER JOIN `Medlem` AS m ON m.`butiksnummer` = bf.`butiksnummer`
LEFT OUTER JOIN `Uthyrning` AS u
    ON u.`medlemsnummer` = m.`medlemsnummer`
   AND u.`filmnummer` = bf.`filmnummer`
LEFT OUTER JOIN `Betyg` AS bg ON bg.`uthyrningsID` = u.`uthyrningsID`
GROUP BY bf.`butiksnummer`, b.`namn`, bf.`filmnummer`, f.`titel`;

-- Visa medelbetygen från vyn. Förväntat: 14 rader.
-- Film 10: medelbetyg 4 i Centrum och 2 i Norr.
SELECT `butiksnummer`, `butik`, `filmnummer`, `titel`, `antal_betyg`, `medelbetyg`
FROM `v_medelbetyg`
ORDER BY `butiksnummer`, `filmnummer`;

-- 13. Hur ser tillgänglighet och medelbetyg ut tillsammans för varje film/butik?
-- Varje vy har en rad per kombination. Koppla på BÅDE butik och film.
-- Förväntat: 14 rader. Exempel: Centrum/Nattåget har 0 lediga och medelbetyg 4.
SELECT s.`butiksnummer`, s.`butik`, s.`filmnummer`, s.`titel`,
       s.`antal_kopior`, s.`antal_uthyrda`, s.`antal_lediga`,
       b.`antal_betyg`, b.`medelbetyg`
FROM `v_filmstatus` AS s
INNER JOIN `v_medelbetyg` AS b
    ON b.`butiksnummer` = s.`butiksnummer`
   AND b.`filmnummer` = s.`filmnummer`
ORDER BY s.`butiksnummer`, s.`filmnummer`;
