-- Labb 2: automatiska regeltester mot vår ursprungliga testdata.
-- Kör hela filen tillsammans EFTER constraints.sql och FÖRE events.sql.
-- Otillåtna ändringar provas avsiktligt. Fel fångas och jämförs med förväntat fel.
-- Varje test avslutas med ROLLBACK: provrader och ändrade värden återställs.
-- AUTO_INCREMENT kan förbruka nummer även vid återställning; det är normalt.
-- Testresultaten ligger i en tillfällig MEMORY-tabell och visas sist.
-- Ändrad testdata kan ge FEL; läs då testraden innan något rättas.

SET NAMES utf8mb4;
USE filmuthyrning_labb2;

DROP TABLE IF EXISTS labb2_testresultat;
CREATE TABLE labb2_testresultat (
    nr INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
    test VARCHAR(150) NOT NULL,
    resultat VARCHAR(3) NOT NULL,
    detalj VARCHAR(600) NOT NULL
) ENGINE=MEMORY DEFAULT CHARSET=utf8mb4;

DELIMITER //
CREATE OR REPLACE PROCEDURE sp_labb2_prova_regel(
    IN p_namn VARCHAR(150), IN p_forvantat_fel INT, IN p_sql TEXT
)
BEGIN
    DECLARE v_fel INT DEFAULT 0;
    DECLARE v_text VARCHAR(500) DEFAULT 'Ändringen tilläts.';
    START TRANSACTION;
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        BEGIN
            GET DIAGNOSTICS CONDITION 1 v_fel = MYSQL_ERRNO, v_text = MESSAGE_TEXT;
        END;
        EXECUTE IMMEDIATE p_sql;
    END;
    ROLLBACK;
    INSERT INTO labb2_testresultat (test,resultat,detalj)
    VALUES (p_namn, IF(v_fel=p_forvantat_fel,'OK','FEL'),
        CONCAT('Förväntat felnummer ',p_forvantat_fel,', fick ',v_fel,'. ',v_text));
END//
DELIMITER ;

-- PK stoppar dubbelt butiksnummer?
CALL sp_labb2_prova_regel('PK stoppar dubbelt butiksnummer', 1062,
    'INSERT INTO Butik VALUES (1,''Test'',''0'',''Gata'',''1'',''00000'',''Test'')');

-- FK kräver en befintlig butik?
CALL sp_labb2_prova_regel('FK kräver en befintlig butik', 1452,
    'INSERT INTO Medlem (namn,adress,medlemskapets_startdatum,butiksnummer) VALUES (''Test'',''Test'',''2026-10-18'',999999)');

-- UNIQUE stoppar två betyg på samma uthyrning?
CALL sp_labb2_prova_regel('UNIQUE stoppar två betyg på samma uthyrning', 1062,
    'INSERT INTO Betyg (betygsvärde,betygsdatum,uthyrningsID) VALUES (4,''2026-10-18'',101)');

-- CHECK stoppar betyg 8?
CALL sp_labb2_prova_regel('CHECK stoppar betyg 8', 4025,
    'UPDATE Betyg SET betygsvärde=8 WHERE betygsID=1');

-- CHECK stoppar negativt kopieantal?
CALL sp_labb2_prova_regel('CHECK stoppar negativt kopieantal', 4025,
    'INSERT INTO Butiksfilm VALUES (3,10,39,-1,''Test'')');

-- CHECK stoppar negativt pris?
CALL sp_labb2_prova_regel('CHECK stoppar negativt pris', 4025,
    'UPDATE Butiksfilm SET hyrpris=-1 WHERE butiksnummer=1 AND filmnummer=10');

-- CHECK stoppar planerat datum före uthyrning?
CALL sp_labb2_prova_regel('CHECK stoppar planerat datum före uthyrning', 4025,
    'UPDATE Uthyrning SET återlämningsdatum=''2020-01-01'' WHERE uthyrningsID=104');

-- CHECK stoppar faktisk återlämning före uthyrning?
CALL sp_labb2_prova_regel('CHECK stoppar faktisk återlämning före uthyrning', 4025,
    'UPDATE Uthyrning SET faktiskt_återlämningsdatum=''2020-01-01'' WHERE uthyrningsID=104');

-- NOT NULL kräver en filmtitel?
CALL sp_labb2_prova_regel('NOT NULL kräver en filmtitel', 1048,
    'INSERT INTO Film (titel,filmlängd) VALUES (NULL,100)');

-- Uthyrning kräver film i medlemsbutiken?
CALL sp_labb2_prova_regel('Uthyrning kräver film i medlemsbutiken', 30002,
    'INSERT INTO Uthyrning (uthyrningsdatum,återlämningsdatum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-21'',33,10)');

-- Uthyrning stoppas när alla kopior är uthyrda?
CALL sp_labb2_prova_regel('Uthyrning stoppas när alla kopior är uthyrda', 30003,
    'INSERT INTO Uthyrning (uthyrningsdatum,återlämningsdatum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-21'',28,10)');

-- Reservation stoppas för en tillgänglig film?
CALL sp_labb2_prova_regel('Reservation stoppas för en tillgänglig film', 30006,
    'INSERT INTO Reservation (registreringsdatum,senast_önskat_datum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-22'',28,30)');

-- Reservation kräver film i medlemsbutiken?
CALL sp_labb2_prova_regel('Reservation kräver film i medlemsbutiken', 30002,
    'INSERT INTO Reservation (registreringsdatum,senast_önskat_datum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-22'',33,10)');

-- Betyg stoppas före återlämning?
CALL sp_labb2_prova_regel('Betyg stoppas före återlämning', 30008,
    'INSERT INTO Betyg (betygsvärde,betygsdatum,uthyrningsID) VALUES (4,''2026-10-18'',104)');

-- Betygsdatum får inte ligga före återlämningen?
CALL sp_labb2_prova_regel('Betygsdatum får inte ligga före återlämningen', 30009,
    'INSERT INTO Betyg (betygsvärde,betygsdatum,uthyrningsID) VALUES (4,''2026-10-15'',109)');

-- Ändring av ett betyg kontrolleras också?
CALL sp_labb2_prova_regel('Ändring av ett betyg kontrolleras också', 30008,
    'UPDATE Betyg SET uthyrningsID=104 WHERE betygsID=1');

-- Byte av medlemsbutik stoppas?
CALL sp_labb2_prova_regel('Byte av medlemsbutik stoppas', 30010,
    'UPDATE Medlem SET butiksnummer=2 WHERE medlemsnummer=28');

-- Lager får inte bli mindre än pågående lån?
CALL sp_labb2_prova_regel('Lager får inte bli mindre än pågående lån', 30011,
    'UPDATE Butiksfilm SET antal_kopior=0 WHERE butiksnummer=1 AND filmnummer=10');

-- Använd lagerpost får inte tas bort?
CALL sp_labb2_prova_regel('Använd lagerpost får inte tas bort', 30013,
    'DELETE FROM Butiksfilm WHERE butiksnummer=1 AND filmnummer=10');

-- Betygsatt uthyrning får inte återöppnas?
CALL sp_labb2_prova_regel('Betygsatt uthyrning får inte återöppnas', 30005,
    'UPDATE Uthyrning SET faktiskt_återlämningsdatum=NULL WHERE uthyrningsID=101');

-- Uthyrningens film får inte bytas i efterhand?
CALL sp_labb2_prova_regel('Uthyrningens film får inte bytas i efterhand', 30004,
    'UPDATE Uthyrning SET filmnummer=20 WHERE uthyrningsID=104');

-- Reservationens medlem får inte bytas?
CALL sp_labb2_prova_regel('Reservationens medlem får inte bytas', 30007,
    'UPDATE Reservation SET medlemsnummer=33 WHERE reservationsID=1');

-- Ny uthyrning tillåts när kopia finns?
CALL sp_labb2_prova_regel('Ny uthyrning tillåts när kopia finns', 0,
    'INSERT INTO Uthyrning (uthyrningsdatum,återlämningsdatum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-21'',28,50)');

-- Reservation av otillgänglig film tillåts?
CALL sp_labb2_prova_regel('Reservation av otillgänglig film tillåts', 0,
    'INSERT INTO Reservation (registreringsdatum,senast_önskat_datum,medlemsnummer,filmnummer) VALUES (''2026-10-18'',''2026-10-22'',28,10)');

-- Betyg efter återlämning tillåts?
CALL sp_labb2_prova_regel('Betyg efter återlämning tillåts', 0,
    'INSERT INTO Betyg (betygsvärde,betygsdatum,uthyrningsID) VALUES (4,''2026-10-18'',109)');

-- Ett giltigt betyg kan ändras?
CALL sp_labb2_prova_regel('Ett giltigt betyg kan ändras', 0,
    'UPDATE Betyg SET betygsvärde=5 WHERE betygsID=1');

-- Samma person kan ha ytterligare en filmroll?
CALL sp_labb2_prova_regel('Samma person kan ha ytterligare en filmroll', 0,
    'INSERT INTO Medverkan VALUES (10,1,''Producent'')');

-- Samma film-person-roll får inte dubbleras?
CALL sp_labb2_prova_regel('Samma film-person-roll får inte dubbleras', 1062,
    'INSERT INTO Medverkan VALUES (10,1,''Regissör'')');

-- Antalet kopior får ökas?
CALL sp_labb2_prova_regel('Antalet kopior får ökas', 0,
    'UPDATE Butiksfilm SET antal_kopior=2 WHERE butiksnummer=1 AND filmnummer=10');

-- Medlemmens namn får ändras?
CALL sp_labb2_prova_regel('Medlemmens namn får ändras', 0,
    'UPDATE Medlem SET namn=''Ali Testnamn'' WHERE medlemsnummer=28');

-- Ändras vyn när en återlämning registreras?
START TRANSACTION;
UPDATE Uthyrning SET faktiskt_återlämningsdatum='2026-10-17' WHERE uthyrningsID=104;
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Återlämning ger 0 uthyrda och 1 ledig', IF(((SELECT COUNT(*) FROM v_filmstatus WHERE butiksnummer=1 AND filmnummer=10 AND antal_uthyrda=0 AND antal_lediga=1)=1),'OK','FEL'), 'Vyn räknar om vid läsning.';
ROLLBACK;
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'ROLLBACK återställer 1 uthyrd och 0 lediga', IF(((SELECT COUNT(*) FROM v_filmstatus WHERE butiksnummer=1 AND filmnummer=10 AND antal_uthyrda=1 AND antal_lediga=0)=1),'OK','FEL'), 'Testets ändring ska vara återställd.';

-- Tas en otillgänglig reservation bort först när sista dagen passerat?
START TRANSACTION;
CALL sp_rensa_utgangna_reservationer('2026-10-19');
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Sista önskade datum gäller hela dagen', IF(((SELECT COUNT(*) FROM Reservation WHERE reservationsID=3)=1),'OK','FEL'), 'Reservation 3 gäller till och med 19 oktober.';
CALL sp_rensa_utgangna_reservationer('2026-10-20');
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Utgången otillgänglig reservation tas bort', IF(((SELECT COUNT(*) FROM Reservation WHERE reservationsID=3)=0 AND (SELECT COUNT(*) FROM Reservation)=3),'OK','FEL'), 'Endast reservation 3 ska tas bort i detta exempel.';
ROLLBACK;
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Rensningstestet återställer fyra reservationer', IF(((SELECT COUNT(*) FROM Reservation)=4),'OK','FEL'), 'Fyra ursprungliga reservationer ska finnas kvar.';

-- Behålls en reservation om filmen är tillgänglig när rensningen görs?
START TRANSACTION;
UPDATE Uthyrning SET faktiskt_återlämningsdatum='2026-10-17' WHERE uthyrningsID=104;
CALL sp_rensa_utgangna_reservationer('2026-10-21');
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Rensning behåller reservation för tillgänglig film', IF(((SELECT COUNT(*) FROM Reservation WHERE reservationsID=1)=1),'OK','FEL'), 'Tillgänglig Nattåget i Centrum ska inte tas bort av denna rensningsregel.';
ROLLBACK;

-- Stämmer databasens innehåll efter testerna?
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Ingen butik har fler lån än kopior', IF(((SELECT COUNT(*) FROM v_filmstatus WHERE antal_lediga<0)=0),'OK','FEL'), 'En negativ tillgänglighet skulle visa överuthyrning.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Alla uthyrningar avser erbjuden film', IF(((SELECT COUNT(*) FROM Uthyrning u JOIN Medlem m ON m.medlemsnummer=u.medlemsnummer LEFT JOIN Butiksfilm bf ON bf.butiksnummer=m.butiksnummer AND bf.filmnummer=u.filmnummer WHERE bf.filmnummer IS NULL)=0),'OK','FEL'), 'Uthyrningens medlemsbutik måste erbjuda filmen.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Alla reservationer avser erbjuden film', IF(((SELECT COUNT(*) FROM Reservation r JOIN Medlem m ON m.medlemsnummer=r.medlemsnummer LEFT JOIN Butiksfilm bf ON bf.butiksnummer=m.butiksnummer AND bf.filmnummer=r.filmnummer WHERE bf.filmnummer IS NULL)=0),'OK','FEL'), 'Reservationens medlemsbutik måste erbjuda filmen.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Alla betyg gäller återlämnade lån', IF(((SELECT COUNT(*) FROM Betyg b JOIN Uthyrning u ON u.uthyrningsID=b.uthyrningsID WHERE u.faktiskt_återlämningsdatum IS NULL OR b.betygsdatum < u.faktiskt_återlämningsdatum)=0),'OK','FEL'), 'Inget betyg ska ligga före återlämningen.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Varje film har minst en genre', IF(((SELECT COUNT(*) FROM Film f LEFT JOIN FilmGenre fg ON fg.filmnummer=f.filmnummer WHERE fg.filmnummer IS NULL)=0),'OK','FEL'), 'Minst en genre kontrolleras vid registrering och med denna slutkontroll.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'LEFT JOIN visar Erik med noll uthyrningar', IF(((SELECT COUNT(u.uthyrningsID) FROM Medlem m LEFT JOIN Uthyrning u ON u.medlemsnummer=m.medlemsnummer WHERE m.medlemsnummer=34)=0 AND (SELECT COUNT(*) FROM Medlem WHERE medlemsnummer=34)=1),'OK','FEL'), 'COUNT på uthyrningsID räknar inte NULL.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Vyerna har fjorton kombinationer', IF(((SELECT COUNT(*) FROM v_filmstatus)=14 AND (SELECT COUNT(*) FROM v_medelbetyg)=14),'OK','FEL'), 'En rad per erbjuden kombination av butik och film.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Nattågets medelbetyg skiljer sig mellan butiker', IF(((SELECT medelbetyg FROM v_medelbetyg WHERE butiksnummer=1 AND filmnummer=10)=4 AND (SELECT medelbetyg FROM v_medelbetyg WHERE butiksnummer=2 AND filmnummer=10)=2),'OK','FEL'), 'Centrum 4 och Norr 2.';
INSERT INTO labb2_testresultat (test,resultat,detalj)
SELECT 'Film utan betyg har NULL i medelbetyg', IF(((SELECT medelbetyg FROM v_medelbetyg WHERE butiksnummer=3 AND filmnummer=80) IS NULL),'OK','FEL'), 'Ett saknat betyg ersätts inte med noll.';

DROP PROCEDURE sp_labb2_prova_regel;

-- Hur gick varje test? OK betyder att databasens svar stämde med förväntningen.
SELECT nr, test, resultat, detalj FROM labb2_testresultat ORDER BY nr;

-- Sammanfattning: alla tester ska vara OK och antal_fel ska vara 0.
SELECT COUNT(*) AS antal_tester,
       SUM(resultat='OK') AS antal_ok,
       SUM(resultat='FEL') AS antal_fel
FROM labb2_testresultat;
