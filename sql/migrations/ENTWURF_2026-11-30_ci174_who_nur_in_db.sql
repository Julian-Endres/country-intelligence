-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-174: 38 WHO-Werte löschen, die die API in der gewählten Gruppe nicht liefert
-- NUR NACH JULIANS PRÜFUNG DER LISTE: reports/2026-11-30_who_nur_in_db.csv (38 Zeilen).
-- Reihenfolge: NACH python3 -m ci.loader.who.who --schreiben (der Loader löscht nicht, er meldet sie als nur_in_db).
--
-- Befund (Abgleich DB-Abzug reports/2026-11-30_who_db_vorher.csv gegen API-Antworten data/raw/who/2026-11-30_2/):
--   37 Werte sind exakt der Wert einer ANDEREN Gruppe, und für dieses Land-Jahr liefert die API nur diese eine Zeile:
--     WSH_SANITATION_BASIC 27 und WSH_WATER_BASIC 5 = Stadt (RESIDENCEAREATYPE_URB) statt gesamt;
--     MDG_0000000003 5 = Mädchen 10–14 statt Frauen 15–19.
--   1 Wert (WHS3_57 MKD 2019 = 0) hat in der API heute keinen Wert mehr (Zeile ohne NumericValue) – zurückgezogen.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Die CSV-Sicherung der 38 Zeilen und die Sperre
-- gegen doppelten Lauf greifen nur beim echten Lauf. Aufruf: docs/BEFEHLE.md §3, Backup vorher §2.
-- =====================================================================
\set ON_ERROR_STOP on

\if :{?ausfuehren}
\set backup_da `test -e ../country-intelligence-backups/2026-11-30_ci174_who_nur_in_db_vorher.csv && echo 1 || echo 0`
SELECT :backup_da = 1 AS backup_schon_da \gset
\if :backup_schon_da
    \echo 'ABBRUCH: Sicherung existiert schon – die Migration lief vermutlich bereits.'
    \quit
\endif
\endif

BEGIN;

CREATE TEMP TABLE l (indicator_code text, iso3 text, jahr text, wert_db double precision,
                     api_gruppe_mit_gleichem_wert text, api_zeilen_land_jahr int) ON COMMIT DROP;
\copy l FROM 'reports/2026-11-30_who_nur_in_db.csv' CSV HEADER

CREATE TEMP TABLE ziel ON COMMIT DROP AS
SELECT i.* FROM indicators i
  JOIN countries c USING (iso_numeric)
  JOIN l ON l.indicator_code = i.indicator_code AND l.iso3 = c.iso_code_3 AND l.jahr = i.time_period
 WHERE abs(i.value - l.wert_db) < 1e-9
   AND i.source_id = (SELECT id FROM sources WHERE short_code = 'WHO');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM l;
    IF n <> 38 THEN RAISE EXCEPTION 'Vorher: Liste hat % Zeilen, erwartet 38', n; END IF;
    SELECT count(*) INTO n FROM ziel;
    IF n <> 38 THEN RAISE EXCEPTION 'Vorher: % von 38 Listenzeilen in der DB gefunden (Code, Land, Jahr, Wert) – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'WHO: one population group per code (CI-174)';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: known_issue zur WHO-Auswahl existiert schon – schon gelaufen?'; END IF;
    RAISE NOTICE 'Kontrolle vorher ok: 38 Zeilen gefunden, alle mit dem Wert aus der Liste';
END $$;

\if :{?ausfuehren}
\copy (SELECT * FROM ziel ORDER BY indicator_code, iso_numeric, time_period) TO '../country-intelligence-backups/2026-11-30_ci174_who_nur_in_db_vorher.csv' CSV HEADER
\endif

DELETE FROM indicators i USING ziel z WHERE i.id = z.id;

INSERT INTO known_issues (scope, source_id, title, description, decision)
SELECT 'source', id, 'WHO: one population group per code (CI-174)',
       'Since 2026-11-30 src/ci/loader/who/who.py loads exactly one population group per code (rule AUSWAHL in the loader, decision Julian 2026-11-30): both sexes and total population; adolescent births females 15–19; adult BMI, diabetes prevalence and physical inactivity 18+; diabetes treatment 30+ (only age group in the API); child BMI 5–19; infant mortality 0–11 months. Before, the first API row won, and the WHO returns rows in varying order per country, so sex, age group or urban/rural were mixed in the DB. 38 values that the API does not deliver for the chosen group were deleted (37 belonged to another group: urban instead of total, girls 10–14 instead of 15–19; 1 withdrawn: WHS3_57 North Macedonia 2019). Backup: 2026-11-30_ci174_who_nur_in_db_vorher.csv.',
       'accepted'
  FROM sources WHERE short_code = 'WHO';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicators i JOIN ziel z ON z.id = i.id;
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % Zeilen da', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'WHO: one population group per code (CI-174)';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: known_issue fehlt'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 38 Zeilen gelöscht, 1 known_issue';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell): der Loader-Trockenlauf meldet je Code nur_in_db 0
--   python3 -u -m ci.loader.who.who 2>&1 | grep -o "nur_in_db': [0-9]*" | sort | uniq -c
