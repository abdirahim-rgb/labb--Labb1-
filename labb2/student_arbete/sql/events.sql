-- Labb 2: automatisk rensning av utgångna, fortfarande otillgängliga reservationer.
-- Kör EFTER constraints.sql och efter att rule_tests.sql visar 45 OK och 0 FEL.
-- Kräver EVENT-behörighet och behörighet att aktivera event_scheduler.
-- XAMPP:s lokala administratörskonto brukar ha dessa behörigheter.
-- Detta är MariaDB:s eget schemalagda jobb och kräver att MariaDB är igång.

SET NAMES utf8mb4;
USE filmuthyrning_labb2;

-- Rensning sker dagligen efter att sista önskade kalenderdagen har passerat.
CREATE OR REPLACE EVENT evt_rensa_utgangna_reservationer
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_DATE + INTERVAL 1 DAY
ON COMPLETION PRESERVE
ENABLE
DO CALL sp_rensa_utgangna_reservationer(CURRENT_DATE);

-- Aktivera MariaDB:s schemaläggare för den nuvarande serverkörningen.
-- Inställningen gäller alla aktiverade event på servern.
-- För att behålla den efter omstart: lägg event_scheduler=ON under [mysqld]
-- i XAMPP:s MySQL-konfigurationsfil my.ini och starta om MySQL.
SET GLOBAL event_scheduler = ON;

-- Är schemaläggaren och labbens event aktiva?
SELECT @@GLOBAL.event_scheduler AS schemalaggare,
       EVENT_NAME AS eventnamn, STATUS AS eventstatus,
       INTERVAL_VALUE AS intervall, INTERVAL_FIELD AS enhet
FROM information_schema.EVENTS
WHERE EVENT_SCHEMA = 'filmuthyrning_labb2'
  AND EVENT_NAME = 'evt_rensa_utgangna_reservationer';