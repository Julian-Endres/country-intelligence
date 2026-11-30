-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-150, Rest: known_issue zu den 4 Werten bei ILO:EMP_TEMP_SEX_ECO_NB
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Beleg (30.11. geprüft):
--   reports/2026-11-14_ilo/wert_geaendert.csv   351 geänderte Werte, genau 4 mit Faktor 0,25: GHA 2023, GHA 2024, GRD 2019, SRB 2025
--   data/raw/ilo/2026-11-14/EMP_TEMP_SEX_ECO_NB.csv   die 4 neuen Werte stehen so in der Rohdatei
--   DB (db_lesen.sh)                            die 4 neuen Werte stehen so in indicators (last_updated 14.11. 18:38)
-- Entscheidung 'fixed', weil die Werte seit dem 14.11. richtig sind; die Ursache des Faktors ist nicht geklärt.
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
     WHERE source_id = 59 AND title LIKE 'ILO: four employment values%';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: Eintrag existiert schon – schon gelaufen?'; END IF;
    SELECT count(*) INTO n
      FROM indicators i JOIN countries c USING (iso_numeric)
      JOIN (VALUES ('GHA', '2023', 12428.596::float8), ('GHA', '2024', 12631.297),
                   ('GRD', '2019', 49.365), ('SRB', '2025', 3066.545)) AS e(iso3, jahr, wert)
        ON c.iso_code_3 = e.iso3 AND i.time_period = e.jahr AND i.value = e.wert
     WHERE i.indicator_code = 'ILO:EMP_TEMP_SEX_ECO_NB' AND i.source_id = 59;
    IF n <> 4 THEN RAISE EXCEPTION 'Vorher: erwartet 4 korrigierte Werte, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 59;
    RAISE NOTICE 'Kontrolle vorher: OK, known_issues zu ILO: % (erwartet 5)', n;
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision, resolved_at)
VALUES ('indicator', 59, 'ILO:EMP_TEMP_SEX_ECO_NB',
        'ILO: four employment values were exactly 4 times too high until 14.11.2026',
        'Until 14.11.2026 four values of ILO:EMP_TEMP_SEX_ECO_NB (thousands of persons) in the database were exactly four times the ILOSTAT value: Ghana 2023 (49,714.384 instead of 12,428.596), Ghana 2024 (50,525.189 instead of 12,631.297), Grenada 2019 (197.458 instead of 49.365) and Serbia 2025 (12,266.18 instead of 3,066.545). The loader run of 14.11.2026 replaced them with the values of the ILOSTAT download of that day (data/raw/ilo/2026-11-14); all 351 changed values are listed in reports/2026-11-14_ilo/wert_geaendert.csv. The cause of the factor has not been established. Older analyses or exports may contain the old values.',
        'fixed', '2026-11-14 18:38:37+01');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE source_id = 59 AND title LIKE 'ILO: four employment values%' AND decision = 'fixed';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: erwartet 1 neuen Eintrag, gefunden %', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 59;
    RAISE NOTICE 'Kontrolle nachher: OK, known_issues zu ILO: %', n;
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
