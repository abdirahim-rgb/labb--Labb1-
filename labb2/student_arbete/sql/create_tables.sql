-- Labb 2, DT139G: skapa databasen och de 12 basrelationerna.
-- Avsett för MariaDB 10.4.32 i XAMPP.
-- Spara som labb2/student_arbete/sql/create_tables.sql i projektet.
-- Kör hela filen i phpMyAdmins SQL-flik när tabellerna ska skapas.

-- Datatyper och val:
-- INT UNSIGNED: heltal från 0 och uppåt, här för identitetsnummer.
-- AUTO_INCREMENT: nytt nummer skapas när ID utelämnas vid INSERT.
-- VARCHAR(n): text med högst n tecken. Telefonnummer/postnummer är text.
-- DECIMAL(p,2): exakta decimaltal med två decimaler, här för kronor.
-- DATE: datum. Filmlängd anges i hela minuter.
-- NOT NULL: värdet får inte saknas. NULL används när uppgift saknas.
-- Namn, textlängder och penningbeloppens storlek är våra designval.
-- InnoDB stöder främmande nycklar. Å, ä och ö stöds av utf8mb4.
-- FK använder standardregeln RESTRICT: refererade rader skyddas mot radering.

SET NAMES utf8mb4;

CREATE DATABASE IF NOT EXISTS `filmuthyrning_labb2`
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_swedish_ci;

USE `filmuthyrning_labb2`;

-- 1. Butik: husnummer kan exempelvis vara '12B'.
CREATE TABLE `Butik` (
    `butiksnummer` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `namn` VARCHAR(100) NOT NULL,
    `telefonnummer` VARCHAR(25) NOT NULL,
    `gata` VARCHAR(100) NOT NULL,
    `husnummer` VARCHAR(10) NOT NULL,
    `postnummer` VARCHAR(10) NOT NULL,
    `stad` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`butiksnummer`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 2. Anställd: flera anställda kan hänvisa till samma butik.
CREATE TABLE `Anställd` (
    `anställningsnummer` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `namn` VARCHAR(150) NOT NULL,
    `lön` DECIMAL(10,2) NOT NULL,
    `roll` VARCHAR(50) NOT NULL,
    `butiksnummer` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`anställningsnummer`),
    CONSTRAINT `fk_anstalld_butik`
        FOREIGN KEY (`butiksnummer`) REFERENCES `Butik` (`butiksnummer`),
    CONSTRAINT `chk_anstalld_lon`
        CHECK (`lön` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 3. Medlem: medlemsnumret är unikt för alla butiker tillsammans.
CREATE TABLE `Medlem` (
    `medlemsnummer` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `namn` VARCHAR(150) NOT NULL,
    `adress` VARCHAR(255) NOT NULL,
    `medlemskapets_startdatum` DATE NOT NULL,
    `butiksnummer` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`medlemsnummer`),
    CONSTRAINT `fk_medlem_butik`
        FOREIGN KEY (`butiksnummer`) REFERENCES `Butik` (`butiksnummer`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 4. Film: titeln behöver inte vara unik. Längden anges i minuter.
CREATE TABLE `Film` (
    `filmnummer` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `titel` VARCHAR(200) NOT NULL,
    `filmlängd` SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (`filmnummer`),
    CONSTRAINT `chk_film_langd`
        CHECK (`filmlängd` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 5. Genre.
CREATE TABLE `Genre` (
    `genreID` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `namn` VARCHAR(50) NOT NULL,
    PRIMARY KEY (`genreID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 6. Filmpersonal: olika personer kan ha samma namn.
CREATE TABLE `Filmpersonal` (
    `filmpersonalID` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `namn` VARCHAR(150) NOT NULL,
    PRIMARY KEY (`filmpersonalID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 7. FilmGenre: film och genre bildar tillsammans primärnyckeln.
CREATE TABLE `FilmGenre` (
    `filmnummer` INT UNSIGNED NOT NULL,
    `genreID` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`filmnummer`, `genreID`),
    CONSTRAINT `fk_filmgenre_film`
        FOREIGN KEY (`filmnummer`) REFERENCES `Film` (`filmnummer`),
    CONSTRAINT `fk_filmgenre_genre`
        FOREIGN KEY (`genreID`) REFERENCES `Genre` (`genreID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 8. Medverkan: samma person kan ha flera olika roller i samma film.
CREATE TABLE `Medverkan` (
    `filmnummer` INT UNSIGNED NOT NULL,
    `filmpersonalID` INT UNSIGNED NOT NULL,
    `filmroll` VARCHAR(50) NOT NULL,
    PRIMARY KEY (`filmnummer`, `filmpersonalID`, `filmroll`),
    CONSTRAINT `fk_medverkan_film`
        FOREIGN KEY (`filmnummer`) REFERENCES `Film` (`filmnummer`),
    CONSTRAINT `fk_medverkan_personal`
        FOREIGN KEY (`filmpersonalID`) REFERENCES `Filmpersonal` (`filmpersonalID`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 9. Butiksfilm: pris, kopior och hylla gäller en film i en viss butik.
CREATE TABLE `Butiksfilm` (
    `butiksnummer` INT UNSIGNED NOT NULL,
    `filmnummer` INT UNSIGNED NOT NULL,
    `hyrpris` DECIMAL(8,2) NOT NULL,
    `antal_kopior` INT NOT NULL,
    `hyllnamn` VARCHAR(50) NOT NULL,
    PRIMARY KEY (`butiksnummer`, `filmnummer`),
    CONSTRAINT `fk_butiksfilm_butik`
        FOREIGN KEY (`butiksnummer`) REFERENCES `Butik` (`butiksnummer`),
    CONSTRAINT `fk_butiksfilm_film`
        FOREIGN KEY (`filmnummer`) REFERENCES `Film` (`filmnummer`),
    CONSTRAINT `chk_butiksfilm_pris`
        CHECK (`hyrpris` >= 0),
    CONSTRAINT `chk_butiksfilm_kopior`
        CHECK (`antal_kopior` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 10. Uthyrning: en rad avser ett uthyrningstillfälle för en film.
-- Återlämningsdatum är planerat datum. Faktiskt datum är NULL tills återlämning.
CREATE TABLE `Uthyrning` (
    `uthyrningsID` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `uthyrningsdatum` DATE NOT NULL,
    `återlämningsdatum` DATE NOT NULL,
    `faktiskt_återlämningsdatum` DATE NULL DEFAULT NULL,
    `medlemsnummer` INT UNSIGNED NOT NULL,
    `filmnummer` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`uthyrningsID`),
    CONSTRAINT `fk_uthyrning_medlem`
        FOREIGN KEY (`medlemsnummer`) REFERENCES `Medlem` (`medlemsnummer`),
    CONSTRAINT `fk_uthyrning_film`
        FOREIGN KEY (`filmnummer`) REFERENCES `Film` (`filmnummer`),
    CONSTRAINT `chk_uthyrning_planerat_datum`
        CHECK (`återlämningsdatum` >= `uthyrningsdatum`),
    CONSTRAINT `chk_uthyrning_faktiskt_datum`
        CHECK (`faktiskt_återlämningsdatum` IS NULL
            OR `faktiskt_återlämningsdatum` >= `uthyrningsdatum`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 11. Reservation: ett eget ID skiljer olika reservationstillfällen.
CREATE TABLE `Reservation` (
    `reservationsID` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `registreringsdatum` DATE NOT NULL,
    `senast_önskat_datum` DATE NOT NULL,
    `medlemsnummer` INT UNSIGNED NOT NULL,
    `filmnummer` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`reservationsID`),
    CONSTRAINT `fk_reservation_medlem`
        FOREIGN KEY (`medlemsnummer`) REFERENCES `Medlem` (`medlemsnummer`),
    CONSTRAINT `fk_reservation_film`
        FOREIGN KEY (`filmnummer`) REFERENCES `Film` (`filmnummer`),
    CONSTRAINT `chk_reservation_datum`
        CHECK (`senast_önskat_datum` >= `registreringsdatum`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- 12. Betyg: högst ett betyg per uthyrning. Vi väljer skalan 1-5.
-- Betygsdatum är valfritt. En uthyrning utan betyg saknar rad i Betyg.
CREATE TABLE `Betyg` (
    `betygsID` INT UNSIGNED NOT NULL AUTO_INCREMENT,
    `betygsvärde` TINYINT UNSIGNED NOT NULL,
    `betygsdatum` DATE NULL DEFAULT NULL,
    `uthyrningsID` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`betygsID`),
    CONSTRAINT `uq_betyg_uthyrning` UNIQUE (`uthyrningsID`),
    CONSTRAINT `fk_betyg_uthyrning`
        FOREIGN KEY (`uthyrningsID`) REFERENCES `Uthyrning` (`uthyrningsID`),
    CONSTRAINT `chk_betyg_varde`
        CHECK (`betygsvärde` BETWEEN 1 AND 5)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_swedish_ci;

-- Senare arbetsblock kompletterar modellen med kontroller mellan tabeller:
-- filmen erbjuds i medlemsbutiken, kopia finns vid uthyrning,
-- reservation gäller otillgänglig film och betyg ges efter återlämning.
-- Då hanteras också reservationers utgång och beräknade uppgifter i vyer.

-- Kontroll: resultatet ska innehålla de 12 tabellerna ovan.
SHOW TABLES;
