-- Labb 2 DT139G: kompletterande verksamhetsregler, MariaDB 10.4 eller senare.
-- Kör EFTER create_tables.sql, insert_data.sql och queries.sql.
-- För befintlig databas: kör bara denna nya fil; skapa inte tabellerna igen.
-- CREATE OR REPLACE gör att denna fil kan köras om.
-- En trigger kör automatiskt sin kontroll när en tabellrad ändras.
-- SIGNAL ger ett fel och stoppar den otillåtna ändringen.

SET NAMES utf8mb4;
USE filmuthyrning_labb2;

DELIMITER //

-- Finns filmen i medlemsbutiken, och hur många kopior är redan uthyrda?
-- Butiksfilm-raden låses under skrivningen så att samma lager kontrolleras
-- i turordning. LOCK IN SHARE MODE läser aktuella uthyrningar.
CREATE OR REPLACE PROCEDURE sp_filmstatus_for_skrivning(
    IN p_medlem INT UNSIGNED,
    IN p_film INT UNSIGNED,
    IN p_uteslut_uthyrning INT UNSIGNED,
    OUT p_kopior INT,
    OUT p_uthyrda INT
)
BEGIN
    DECLARE v_butik INT UNSIGNED DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET p_kopior = NULL;

    SELECT butiksnummer INTO v_butik
    FROM Medlem WHERE medlemsnummer = p_medlem LOCK IN SHARE MODE;
    IF v_butik IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30001,
            MESSAGE_TEXT = 'Medlemmen finns inte.';
    END IF;

    SET p_kopior = NULL;
    SELECT antal_kopior INTO p_kopior
    FROM Butiksfilm
    WHERE butiksnummer = v_butik AND filmnummer = p_film
    FOR UPDATE;
    IF p_kopior IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30002,
            MESSAGE_TEXT = 'Filmen erbjuds inte i medlemmens butik.';
    END IF;

    SELECT COUNT(*) INTO p_uthyrda
    FROM Uthyrning AS u
    INNER JOIN Medlem AS m ON m.medlemsnummer = u.medlemsnummer
    WHERE m.butiksnummer = v_butik AND u.filmnummer = p_film
      AND u.`faktiskt_återlämningsdatum` IS NULL
      AND (p_uteslut_uthyrning IS NULL OR u.uthyrningsID != p_uteslut_uthyrning)
    LOCK IN SHARE MODE;
END//

-- Får ett nytt lån registreras i butiken?
CREATE OR REPLACE TRIGGER tr_uthyrning_insert
BEFORE INSERT ON Uthyrning FOR EACH ROW
BEGIN
    DECLARE v_kopior INT;
    DECLARE v_uthyrda INT;
    CALL sp_filmstatus_for_skrivning(
        NEW.medlemsnummer, NEW.filmnummer, NULL, v_kopior, v_uthyrda);
    IF NEW.`faktiskt_återlämningsdatum` IS NULL AND v_uthyrda >= v_kopior THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30003,
            MESSAGE_TEXT = 'Ingen ledig kopia finns i medlemmens butik.';
    END IF;
END//

-- En datumändring får inte överbelägga lagret eller göra ett befintligt betyg ogiltigt.
-- Identiteten på en registrerad uthyrning ändras inte i denna modell.
CREATE OR REPLACE TRIGGER tr_uthyrning_update
BEFORE UPDATE ON Uthyrning FOR EACH ROW
BEGIN
    DECLARE v_kopior INT;
    DECLARE v_uthyrda INT;
    IF NEW.uthyrningsID != OLD.uthyrningsID
       OR NEW.medlemsnummer != OLD.medlemsnummer
       OR NEW.filmnummer != OLD.filmnummer THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30004,
            MESSAGE_TEXT = 'Uthyrningens ID, medlem och film får inte bytas.';
    END IF;
    IF EXISTS (
        SELECT 1 FROM Betyg
        WHERE uthyrningsID = OLD.uthyrningsID
          AND (NEW.`faktiskt_återlämningsdatum` IS NULL
               OR betygsdatum < NEW.`faktiskt_återlämningsdatum`)
        LOCK IN SHARE MODE
    ) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30005,
            MESSAGE_TEXT = 'Återlämningen kan inte ändras så att ett befintligt betyg blir ogiltigt.';
    END IF;
    CALL sp_filmstatus_for_skrivning(
        NEW.medlemsnummer, NEW.filmnummer, OLD.uthyrningsID, v_kopior, v_uthyrda);
    IF NEW.`faktiskt_återlämningsdatum` IS NULL AND v_uthyrda >= v_kopior THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30003,
            MESSAGE_TEXT = 'Ingen ledig kopia finns för att öppna uthyrningen.';
    END IF;
END//

-- Gäller den nya reservationen en film som är otillgänglig i rätt butik?
CREATE OR REPLACE TRIGGER tr_reservation_insert
BEFORE INSERT ON Reservation FOR EACH ROW
BEGIN
    DECLARE v_kopior INT;
    DECLARE v_uthyrda INT;
    CALL sp_filmstatus_for_skrivning(
        NEW.medlemsnummer, NEW.filmnummer, NULL, v_kopior, v_uthyrda);
    IF v_uthyrda < v_kopior THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30006,
            MESSAGE_TEXT = 'Filmen är redan tillgänglig och behöver inte reserveras.';
    END IF;
END//

-- Deadline får ändras enligt CHECK. Byte av medlem eller film görs som en ny reservation.
-- En befintlig reservation får finnas kvar när filmen blir tillgänglig.
CREATE OR REPLACE TRIGGER tr_reservation_update
BEFORE UPDATE ON Reservation FOR EACH ROW
BEGIN
    IF NEW.reservationsID != OLD.reservationsID
       OR NEW.medlemsnummer != OLD.medlemsnummer
       OR NEW.filmnummer != OLD.filmnummer THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30007,
            MESSAGE_TEXT = 'Skapa en ny reservation för en annan medlem eller film.';
    END IF;
END//

-- Hör betyget till en återlämnad uthyrning? Är ett angivet betygsdatum rimligt?
CREATE OR REPLACE PROCEDURE sp_kontrollera_betyg(
    IN p_uthyrning INT UNSIGNED, IN p_betygsdatum DATE
)
BEGIN
    DECLARE v_datum DATE DEFAULT NULL;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_datum = NULL;
    SELECT `faktiskt_återlämningsdatum` INTO v_datum
    FROM Uthyrning WHERE uthyrningsID = p_uthyrning
    LOCK IN SHARE MODE;
    IF v_datum IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30008,
            MESSAGE_TEXT = 'Betyg kräver en befintlig och återlämnad uthyrning.';
    END IF;
    IF p_betygsdatum IS NOT NULL AND p_betygsdatum < v_datum THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30009,
            MESSAGE_TEXT = 'Betygsdatum får inte vara före faktisk återlämning.';
    END IF;
END//

CREATE OR REPLACE TRIGGER tr_betyg_insert
BEFORE INSERT ON Betyg FOR EACH ROW
BEGIN
    CALL sp_kontrollera_betyg(NEW.uthyrningsID, NEW.betygsdatum);
END//

CREATE OR REPLACE TRIGGER tr_betyg_update
BEFORE UPDATE ON Betyg FOR EACH ROW
BEGIN
    CALL sp_kontrollera_betyg(NEW.uthyrningsID, NEW.betygsdatum);
END//

-- Butik härleds via medlemmen. Ett butiksbyte skulle flytta även lånehistoriken.
CREATE OR REPLACE TRIGGER tr_medlem_update
BEFORE UPDATE ON Medlem FOR EACH ROW
BEGIN
    IF NEW.butiksnummer != OLD.butiksnummer THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30010,
            MESSAGE_TEXT = 'Byte av medlemsbutik ingår inte i denna modell.';
    END IF;
END//

-- Lagerantal får inte sänkas under antalet pågående uthyrningar.
CREATE OR REPLACE TRIGGER tr_butiksfilm_update
BEFORE UPDATE ON Butiksfilm FOR EACH ROW
BEGIN
    DECLARE v_uthyrda INT;
    IF NEW.butiksnummer != OLD.butiksnummer OR NEW.filmnummer != OLD.filmnummer THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30012,
            MESSAGE_TEXT = 'Butik och film i en lagerpost får inte bytas.';
    END IF;
    SELECT COUNT(*) INTO v_uthyrda
    FROM Uthyrning AS u
    INNER JOIN Medlem AS m ON m.medlemsnummer = u.medlemsnummer
    WHERE m.butiksnummer = OLD.butiksnummer AND u.filmnummer = OLD.filmnummer
      AND u.`faktiskt_återlämningsdatum` IS NULL
    LOCK IN SHARE MODE;
    IF NEW.antal_kopior < v_uthyrda THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30011,
            MESSAGE_TEXT = 'Antal kopior får inte vara mindre än antalet pågående uthyrningar.';
    END IF;
END//

-- En lagerpost som behövs för uthyrningshistorik eller reservationer bevaras.
CREATE OR REPLACE TRIGGER tr_butiksfilm_delete
BEFORE DELETE ON Butiksfilm FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1 FROM Uthyrning AS u
        INNER JOIN Medlem AS m ON m.medlemsnummer = u.medlemsnummer
        WHERE m.butiksnummer = OLD.butiksnummer AND u.filmnummer = OLD.filmnummer
        LOCK IN SHARE MODE
    ) OR EXISTS (
        SELECT 1 FROM Reservation AS r
        INNER JOIN Medlem AS m ON m.medlemsnummer = r.medlemsnummer
        WHERE m.butiksnummer = OLD.butiksnummer AND r.filmnummer = OLD.filmnummer
        LOCK IN SHARE MODE
    ) THEN
        SIGNAL SQLSTATE '45000' SET MYSQL_ERRNO = 30013,
            MESSAGE_TEXT = 'Lagerposten används av uthyrningar eller reservationer.';
    END IF;
END//

-- Vilka reservationer har passerat sin sista dag utan att filmen är tillgänglig?
-- Sista önskade datum gäller hela kalenderdagen. Rensning sker därefter.
-- Datumparameter gör det möjligt att testa utan att ändra datorns klocka.
CREATE OR REPLACE PROCEDURE sp_rensa_utgangna_reservationer(IN p_datum DATE)
BEGIN
    DELETE r
    FROM Reservation AS r
    INNER JOIN Medlem AS m ON m.medlemsnummer = r.medlemsnummer
    LEFT JOIN v_filmstatus AS s
      ON s.butiksnummer = m.butiksnummer AND s.filmnummer = r.filmnummer
    WHERE r.`senast_önskat_datum` < p_datum
      AND COALESCE(s.antal_lediga, 0) <= 0;
END//

DELIMITER ;

-- Vilka kompletterande objekt har installerats?
-- Förväntat: 9 triggers och 3 procedurer.

SELECT 'Verksamhetstriggers' AS kontroll, COUNT(*) AS antal
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'filmuthyrning_labb2'
  AND TRIGGER_NAME IN (
    'tr_uthyrning_insert','tr_uthyrning_update',
    'tr_reservation_insert','tr_reservation_update',
    'tr_betyg_insert','tr_betyg_update',
    'tr_medlem_update','tr_butiksfilm_update',
    'tr_butiksfilm_delete'
)

UNION ALL

SELECT 'Verksamhetsprocedurer', COUNT(*)
FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'filmuthyrning_labb2'
  AND ROUTINE_NAME IN (
    'sp_filmstatus_for_skrivning',
    'sp_kontrollera_betyg',
    'sp_rensa_utgangna_reservationer'
);
