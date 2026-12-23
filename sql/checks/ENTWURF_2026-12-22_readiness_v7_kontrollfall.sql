-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – Kontrollfall zum Readiness-Check v7 (R2.8, R2.9, R2.10, R4.9)
-- Zweck: beweisen, dass die vier neuen Pflichtprüfungen einen Fehler auch MELDEN und nicht nur grün sind.
-- Baut absichtliche Fehler ein, ruft den Check auf und nimmt alles mit ROLLBACK zurück.
-- NUR in einer Test-DB, deren Name mit ci_test beginnt; sonst bricht die Datei vor der ersten Änderung ab.
--
-- Aufruf (Shell, Repo-Wurzel; ZIEL ist eine Test-DB aus einem Backup, siehe docs/BEFEHLE.md):
--   psql -d "$ZIEL" -X -f sql/checks/2026-11-15_readiness_check.sql > /tmp/vorher.txt 2>&1
--   psql -d "$ZIEL" -X -f sql/checks/ENTWURF_2026-12-22_readiness_v7_kontrollfall.sql > /tmp/kontrollfall.txt 2>&1
--   grep -E '\| (R2.8|R2.9|R2.10|R4.9) ' /tmp/vorher.txt /tmp/kontrollfall.txt
-- Erwartet gegenüber vorher: R2.8 +3, R2.9 +1, R2.10 +5, R4.9 +1. Steht eine Zahl gleich, prüft die Prüfung nichts.
-- =====================================================================
\set ON_ERROR_STOP on
SELECT current_database() LIKE 'ci\_test%' AS ist_test \gset
\if :ist_test
\else
\echo 'ABBRUCH: keine Test-DB (Name muss mit ci_test beginnen). Nichts geändert.'
\quit
\endif

BEGIN;

-- Fehler 1: Niger verschwindet aus WHO. Erwartet: R2.8 +2 (Paare Niger/Nigeria und Nicaragua/Niger), R2.9 +1
DELETE FROM indicators i USING countries c, sources s
WHERE c.iso_numeric = i.iso_numeric AND s.id = i.source_id AND c.iso_code_3 = 'NER' AND s.short_code = 'WHO';

-- Fehler 2: Die Slowakei trägt in TI die Werte Sloweniens. Erwartet: R2.8 +1 (Werte gleich)
UPDATE indicators a SET value = b.value
FROM indicators b, countries ca, countries cb, sources s
WHERE ca.iso_numeric = a.iso_numeric AND ca.iso_code_3 = 'SVK' AND cb.iso_numeric = b.iso_numeric AND cb.iso_code_3 = 'SVN'
  AND a.source_id = s.id AND b.source_id = s.id AND s.short_code = 'TI'
  AND a.indicator_code = b.indicator_code AND a.time_period = b.time_period;

-- Fehler 3a und 3b: Ostdeutschland mit einem TI-Wert von 2020. Erwartet: R2.10 +2 (außerhalb der Gültigkeit; TI ohne Konvention)
INSERT INTO indicators (iso_numeric, indicator_code, source_id, value, time_period)
SELECT '278', min(m.indicator_code), s.id, 50, '2020'
FROM sources s JOIN indicator_metadata m ON m.source_id = s.id WHERE s.short_code = 'TI' GROUP BY s.id;

-- Fehler 3c: Westdeutschland ohne Nachfolger-Eintrag. Erwartet: R2.10 +1
DELETE FROM country_successors WHERE predecessor_iso = '280';

-- Fehler 3d: zwei Länder mit demselben gw_code und demselben cow_code. Erwartet: R2.10 +2
UPDATE countries SET gw_code = 99999, cow_code = 99999 WHERE iso_code_3 IN ('BOL', 'DEU');
-- Nicht nachgestellt: Prüfung 6 (Sicht countries_heute), dafür müsste die Sicht selbst geändert werden.

-- Fehler 4: ein Code verliert seinen loader_script. Erwartet: R4.9 +1
UPDATE indicator_metadata SET loader_script = NULL
WHERE indicator_code = (SELECT min(indicator_code) FROM indicator_metadata
                        WHERE status = 'active' AND coalesce(trim(loader_script), '') <> '');

\ir 2026-11-15_readiness_check.sql

ROLLBACK;
\echo 'ROLLBACK: Test-DB unverändert.'
