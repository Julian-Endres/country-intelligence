-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-149: known_issues für WID (6 Einträge, nur INSERT, nichts gelöscht)
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Wer diese Datei ausführt, entscheidet: negative Werte bleiben (Quellwerte), die Frankreich-Reihen
-- WID:spllinf992 bleiben (accepted mit Hinweis). Soll anders entschieden werden, vorher ändern.
-- Beleg (30.11.): Vergleich data/raw/wid/unbekannt/wid_all_data.zip gegen die DB für alle 215 Länder:
--   274.558 Werte gleich, 0 abweichend, 0 nur Rohdatei, 0 nur DB, 0 Dubletten (BOL, DEU, USA, JPN, NGA, FRA vollständig).
--   Die Zahlen zur Extrapolation (215 / 131 / 40) stammen aus den Dateien WID_metadata_<Land>.csv im selben ZIP.
-- Die Zahlen aus der DB werden unten vor dem Schreiben nachgezählt.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; m integer;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM sources WHERE id = 67 AND short_code = 'WID') THEN
        RAISE EXCEPTION 'Quelle 67 ist nicht WID – Abbruch';
    END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 67 AND title LIKE 'WID:%';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % WID-known_issues existieren schon – schon gelaufen?', n; END IF;

    SELECT count(*), count(DISTINCT iso_numeric) INTO n, m FROM indicators
     WHERE indicator_code = 'WID:shwealj992:p0p50' AND value < 0;
    IF n <> 218 OR m <> 14 THEN RAISE EXCEPTION 'Vorher shwealj992: % Werte, % Länder (erwartet 218, 14)', n, m; END IF;
    SELECT count(*) INTO n FROM indicators a JOIN indicators b USING (iso_numeric, time_period)
     WHERE a.indicator_code = 'WID:shwealj992:p0p50' AND a.value < 0
       AND b.indicator_code = 'WID:rhwealj992:p0p100' AND b.value < 0;
    SELECT count(*) INTO m FROM indicators WHERE indicator_code = 'WID:rhwealj992:p0p100' AND value < 0;
    IF n <> 218 OR m <> 218 THEN RAISE EXCEPTION 'Vorher rhwealj992: % gemeinsam, % negativ (erwartet 218, 218)', n, m; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'WID:lpfghgi999:p99p100' AND value < 0;
    SELECT count(*) INTO m FROM indicators WHERE indicator_code = 'WID:lpfghgi999:p90p100' AND value < 0;
    IF n <> 11 OR m <> 1 THEN RAISE EXCEPTION 'Vorher lpfghgi999: % und % (erwartet 11 und 1)', n, m; END IF;
    SELECT count(*) INTO n FROM indicators WHERE value < 0 AND indicator_code IN
        ('WID:scaincj992:p0p50', 'WID:ehfcari999:p0p100', 'WID:khfcari999:p0p100', 'WID:khfghgi999:p0p100');
    IF n <> 15 THEN RAISE EXCEPTION 'Vorher übrige negative Werte: % (erwartet 15)', n; END IF;
    SELECT count(*) FILTER (WHERE indicator_code = 'WID:gcaincj992:p0p100'),
           count(*) FILTER (WHERE indicator_code = 'WID:ghwealj992:p0p100') INTO n, m
      FROM indicators WHERE value > 1 AND indicator_code IN ('WID:gcaincj992:p0p100', 'WID:ghwealj992:p0p100');
    IF n <> 2 OR m <> 12 THEN RAISE EXCEPTION 'Vorher Gini > 1: % und % (erwartet 2 und 12)', n, m; END IF;
    SELECT count(*), count(DISTINCT iso_numeric) INTO n, m FROM indicators WHERE indicator_code LIKE 'WID:spllinf992:%';
    IF n <> 135 OR m <> 1 THEN RAISE EXCEPTION 'Vorher spllinf992: % Werte, % Länder (erwartet 135, 1)', n, m; END IF;
    -- Länder, deren Reihe 1980–2024 mit der eines anderen Landes identisch ist
    WITH reihe AS (
        SELECT iso_numeric, string_agg(time_period || '=' || round(value::numeric, 6), ';' ORDER BY time_period) AS r
          FROM indicators
         WHERE indicator_code = 'WID:sptincj992:p0p50' AND time_period BETWEEN '1980' AND '2024'
         GROUP BY iso_numeric
    ), gruppe AS (SELECT r, count(*) AS laender FROM reihe GROUP BY r HAVING count(*) > 1)
    SELECT COALESCE(sum(laender), 0), count(*) INTO n, m FROM gruppe;
    IF n <> 56 OR m <> 5 THEN RAISE EXCEPTION 'Vorher identische Reihen: % Länder in % Gruppen (erwartet 56 in 5)', n, m; END IF;
    RAISE NOTICE 'Kontrolle vorher: OK';
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision) VALUES
('source', 67, NULL,
 'WID: many income series are extrapolated or imputed but stored with obs_status A',
 'In the WID download used here (data/raw/wid/unbekannt/wid_all_data.zip), the country metadata files mark extrapolated years for the pre-tax national income shares (sptincj992) in all 215 loaded countries; for 131 countries an extrapolated range covers all years 1980-2024, and 40 method texts state imputation with regional averages. 56 countries share an identical WID:sptincj992:p0p50 series 1980-2024 with at least one other country (5 groups); Bolivia is identical with 13 Latin American and Caribbean countries (also p90p100, p99p100, gptincj992, rptincj992). Mexico and Bolivia are marked as extrapolated for the whole period 1980-2024. The loader stores every value with obs_status A. Do not compare countries within such a group; check WID_metadata_<country>.csv before using a series.',
 'accepted'),
('indicator', 67, 'WID:shwealj992:p0p50',
 'WID: negative wealth share of the bottom 50 % is a source value (218 values, 14 countries)',
 'WID:shwealj992:p0p50 has 218 negative values in 14 countries (minimum about -0.11). They are identical to the WID raw file (checked 30.11.2026). Net wealth is assets minus debt and can be negative for the bottom half.',
 'accepted'),
('indicator', 67, 'WID:rhwealj992:p0p100',
 'WID: wealth ratio top 10 % / bottom 50 % is negative or extreme where bottom wealth is negative',
 'WID:rhwealj992:p0p100 is negative in exactly the 218 country-years in which WID:shwealj992:p0p50 is negative (about -18,905 to -30). Where the bottom 50 % share is close to zero the ratio becomes very large (up to about 434,545). All values are identical to the WID raw file (checked 30.11.2026). The ratio has no meaningful order in these cases; exclude it from rankings and averages.',
 'accepted'),
('indicator', 67, 'WID:lpfghgi999:p99p100',
 'WID: negative per-capita emissions of the top 1 % are source values (11 values)',
 'WID:lpfghgi999:p99p100 has 11 negative values (minimum -413.9 t CO2 equivalent per capita; Kyrgyzstan 8, Liberia 1, Mauritius 1, Singapore 1; years between 1980 and 2005), WID:lpfghgi999:p90p100 has one (Singapore 1997). They are identical to the WID raw file (checked 30.11.2026). The reason for the negative values has not been checked in the WID methodology.',
 'accepted'),
('source', 67, NULL,
 'WID: further source values outside the expected range (negative values, Gini above 1)',
 'Identical to the WID raw file (checked 30.11.2026): negative values in WID:scaincj992:p0p50 (4, Czechia), WID:ehfcari999:p0p100 (5) and WID:khfcari999:p0p100 (5, Brunei and Azerbaijan) and WID:khfghgi999:p0p100 (1, South Korea); Gini coefficients above 1 in WID:gcaincj992:p0p100 (2, Czechia) and WID:ghwealj992:p0p100 (12, South Africa). A Gini above 1 is possible only when part of the incomes or wealth is negative.',
 'accepted'),
('source', 67, NULL,
 'WID: spllinf992 percentile codes exist only for France; female labour income share not loaded',
 'WID:spllinf992 (pre-tax labour income, population: adult women) is loaded as p0p50, p90p100 and p99p100. In the WID raw file only France has these percentiles (1970-2014, 45 values per code, 135 values, identical to the raw file). The series with broad coverage is spllinf992 p0p100, the female labour income share (216 countries of the countries table in the raw file, mostly 1990-2024); it is not loaded because the loader selects the share percentiles for this variable.',
 'accepted');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 67 AND title LIKE 'WID:%';
    IF n <> 6 THEN RAISE EXCEPTION 'Nachher: erwartet 6 neue WID-known_issues, gefunden %', n; END IF;
    RAISE NOTICE 'Kontrolle nachher: OK, 6 WID-known_issues';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, scope, indicator_code, decision, left(title, 90) AS titel FROM known_issues WHERE source_id = 67 ORDER BY id;"
