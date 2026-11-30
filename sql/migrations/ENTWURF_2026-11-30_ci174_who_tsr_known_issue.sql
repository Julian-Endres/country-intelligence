-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-174: WHO:TB_c_new_tsr als known_issue (ausgesetzt, Altwerte nicht prüfbar)
-- Julian 30.11.: Code bleibt ausgesetzt, die alten Werte bleiben, Befund dokumentieren.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Fügt genau 1 Zeile in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Beleg: Abfrage 30.11. (4.992 Werte, 198 Länder, 1995–2023, geladen 25.05.2026); API am 30.11. mit HTTP 200
-- und leerer Liste; Prüfskript vom 24.11. (0 Zeilen).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE id = 2 AND short_code = 'WHO';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: sources 2 ist nicht WHO – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE indicator_code = 'WHO:TB_c_new_tsr';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Eintrag/Einträge zu WHO:TB_c_new_tsr – Abbruch', n; END IF;
    -- Die Zahlen der Beschreibung gelten nur für diesen Stand
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'WHO:TB_c_new_tsr';
    IF n <> 4992 THEN RAISE EXCEPTION 'Vorher: % Werte statt 4992 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'WHO:TB_c_new_tsr'
       AND last_updated::date <> DATE '2026-05-25';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Werte nicht vom 25.05.2026 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('ci174.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, WHO:TB_c_new_tsr 4992 Werte', n;
END $$;

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision, decided_by)
VALUES (
    'indicator', 2, 'WHO:TB_c_new_tsr',
    'CI-174 WHO:TB_c_new_tsr suspended: values loaded 2026-05-25 cannot be verified',
    'The WHO GHO API returns no rows for TB_c_new_tsr (checked 2026-11-24 and 2026-11-30, HTTP 200 with an empty list), the code was probably changed. '
    || 'src/ci/loader/who/who.py therefore does not fetch it. The 4,992 stored values (198 countries, 1995-2023) come from the old loader of 2026-05-25 and were not re-checked in the CI-174 reload. '
    || 'The old loader ignored the API dimensions and kept the first row per country and year; whether this code had several groups at that time cannot be checked. '
    || '— ACCEPTED for DB v1.0 (2026-11-30, Julian), nothing deleted; follow-up: find the current code (backlog CI-66).',
    'accepted', 'julian'
);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE indicator_code = 'WHO:TB_c_new_tsr' AND source_id = 2 AND decision = 'accepted';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: % Einträge statt 1 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('ci174.vorher')::integer + 1 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 1 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 1 Eintrag neu, known_issues %', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, scope, indicator_code, decision, left(title, 80) AS titel FROM known_issues WHERE indicator_code = 'WHO:TB_c_new_tsr';"
