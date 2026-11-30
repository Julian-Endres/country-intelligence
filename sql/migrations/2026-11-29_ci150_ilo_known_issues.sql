-- =====================================================================
-- ENTWURF (Claude, 29.11.2026) – CI-150: known_issues für ILO
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Stand der fünf Punkte aus dem Backlog (geprüft 29.11. per db_lesen.sh, reports/2026-11-29_ilo_stand.txt):
--   (1) Flag A mehrdeutig  → schon erledigt: known_issue 31 (CI-171, 24.11.). Hier nichts.
--   (2) HOW_2TOT 2026/2027 → schon erledigt: 366 Werte stehen auf obs_status F (183 Länder × 2 Jahre), Doku in
--       known_issue der Prognosewerte (24.11., Nachtrag Block 3). Hier nichts.
--   (3) Kosovo fehlt in countries   → NEU: 1 known_issue (Rohdatei 14.11.: 4.238 Zeilen mit KOS in 5 Dateien).
--   (4) Bereinigung vom 14.11.      → NEU: 1 known_issue (56.398 NULL-Dubletten, 291 zurückgezogene Werte).
--   (5) Quellwerte                  → NEU: 2 known_issues (Montserrat 100,0 in 2001/2011, Sierra Leone 0,0 in 2004);
--       beide in der Rohdatei ohne Flag, so geliefert.
-- Nicht hier: die 4 EMP_TEMP-Werte aus dem Backlog ("genau 4-mal zu hoch korrigiert"): in den Migrationen im Repo
--             kein Beleg gefunden; erst belegen (Julian: Backup 2026-11-14 oder Loader-Änderung), dann eintragen.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 59 AND short_code = 'ILO') THEN
        RAISE EXCEPTION 'Quelle 59 ist nicht ILO – Abbruch';
    END IF;
    SELECT count(*) INTO n FROM known_issues
     WHERE source_id = 59 AND (title LIKE 'ILO: Kosovo%' OR title LIKE 'ILO: clean-up%'
                               OR title LIKE 'ILO: source value%');
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % ILO-known_issues dieses Entwurfs existieren schon – schon gelaufen?', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 59;
    RAISE NOTICE 'Vorher: known_issues zu ILO (source_id 59): % (erwartet 2: 31 und die Prognose-Notiz)', n;
    SELECT count(*) INTO n FROM countries WHERE iso_code_3 IN ('XKX', 'KOS') OR name ILIKE '%kosovo%';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: Kosovo steht inzwischen in countries (%) – Text prüfen', n; END IF;
    SELECT count(*) INTO n FROM indicators i JOIN countries c USING (iso_numeric)
     WHERE (i.indicator_code = 'ILO:EAP_DWAP_SEX_AGE_RT' AND c.name ILIKE 'Montserrat'
            AND i.time_period IN ('2001', '2011') AND i.value = 100)
        OR (i.indicator_code = 'ILO:SDG_0852_SEX_AGE_RT' AND c.name ILIKE 'Sierra Leone'
            AND i.time_period = '2004' AND i.value = 0);
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: erwartet 3 Quellwerte (Montserrat 2001, 2011; Sierra Leone 2004), gefunden %', n; END IF;
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'source', s.id, NULL,
       'ILO: Kosovo (KOS) is not loaded',
       'The ILOSTAT files of 14.11.2026 contain Kosovo under the code KOS (4,238 rows in 5 of 9 files: EAP_DWAP_SEX_AGE_RT_A, EAR_EHRA_SEX_NB_A, EMP_TEMP_SEX_ECO_NB, HOW_TEMP_SEX_ECO_NB_A, SDG_0852_SEX_AGE_RT_A). Kosovo is not in the table countries, so these rows are not loaded. Decision 24.11.2026: Kosovo is discarded until Weg A (CI-105) gives it its own unit; nothing is assigned to Serbia.',
       'accepted'
FROM sources s WHERE s.id = 59;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'source', s.id, NULL,
       'ILO: clean-up of 14.11.2026 (duplicates and withdrawn values removed)',
       'On 14.11.2026 the ILO data was brought to the state of the ILOSTAT download of that day (data/raw/ilo/2026-11-14): 56,398 duplicate rows without source_id and 291 values that ILOSTAT no longer supplies were deleted (migration sql/migrations/2026-11-14_ilo_bereinigung.sql, list of the withdrawn values with their old value in reports/2026-11-14_ilo/nur_in_db.csv). Older analyses or exports of ILO values may differ from today.',
       'accepted'
FROM sources s WHERE s.id = 59;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', s.id, 'ILO:EAP_DWAP_SEX_AGE_RT',
       'ILO: source value labour force participation 100 % (Montserrat 2001, 2011)',
       'ILOSTAT delivers a labour force participation rate of exactly 100.0 for Montserrat in 2001 and 2011 (all sexes and age bands, no obs_status flag; file EAP_DWAP_SEX_AGE_RT_A.csv of 14.11.2026). The value is kept as delivered; it is implausible for a population, probably a small-island census artefact. Exclude it from comparisons.',
       'accepted'
FROM sources s WHERE s.id = 59;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', s.id, 'ILO:SDG_0852_SEX_AGE_RT',
       'ILO: source value unemployment rate 0.0 (Sierra Leone 2004)',
       'ILOSTAT delivers an unemployment rate of exactly 0.0 for Sierra Leone in 2004 (both sexes and each sex, age 15+, no obs_status flag; file SDG_0852_SEX_AGE_RT_A.csv of 14.11.2026). The value is kept as delivered. Exclude it from comparisons.',
       'accepted'
FROM sources s WHERE s.id = 59;

-- Kontrolle nachher
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE source_id = 59 AND (title LIKE 'ILO: Kosovo%' OR title LIKE 'ILO: clean-up%' OR title LIKE 'ILO: source value%');
    IF n <> 4 THEN RAISE EXCEPTION 'Nachher: erwartet 4 neue ILO-known_issues, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 59;
    RAISE NOTICE 'Kontrolle nachher: OK, known_issues zu ILO insgesamt: %', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, scope, indicator_code, decision, left(title, 80) AS titel FROM known_issues WHERE source_id = 59 ORDER BY id;"
