USE filmuthyrning_labb2;

START TRANSACTION;

-- Hur många kopior är uthyrda och lediga före återlämningen?
SELECT 'Före ändringen' AS steg, antal_uthyrda, antal_lediga
FROM v_filmstatus
WHERE butiksnummer = 1 AND filmnummer = 10;

-- Registrera att uthyrning 104 återlämnas den 17 oktober.
UPDATE Uthyrning
SET `faktiskt_återlämningsdatum` = '2026-10-17'
WHERE uthyrningsID = 104
  AND `faktiskt_återlämningsdatum` IS NULL;

-- Hur ser antalen ut efter återlämningen?
SELECT 'Efter UPDATE' AS steg, antal_uthyrda, antal_lediga
FROM v_filmstatus
WHERE butiksnummer = 1 AND filmnummer = 10;

-- Ångra teständringen.
ROLLBACK;

-- Är antalen tillbaka som före testet?
SELECT 'Efter ROLLBACK' AS steg, antal_uthyrda, antal_lediga
FROM v_filmstatus
WHERE butiksnummer = 1 AND filmnummer = 10;