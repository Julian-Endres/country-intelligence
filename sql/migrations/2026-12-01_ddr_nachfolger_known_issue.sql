-- =====================================================================
-- ENTWURF (Claude, 01.12.2026) – DDR: Tschechoslowakei und Jugoslawien liegen auf Nachfolgestaaten
-- Tabelle international.diplomatic_representation (Quelle DDR, Diplometrics).
-- Vorschlag aus dem DDR-Thread 30.11. (noch NICHT von Julian entschieden): als known_issue
-- 'accepted' festhalten, nichts löschen, Behebung beim Neuaufbau nach v1.0 (wie DASID, CI-206).
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Fügt genau 1 Zeile in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Zahlen: 432.645 Zeilen und 8.653 betroffene Zeilen stammen aus dem DDR-Thread (30.11., Abfrage
-- als ci_agent_readonly). Claude konnte sie am 01.12. nicht selbst abfragen; der Probelauf
-- prüft sie und bricht ab, wenn sie nicht stimmen (dann zeigt die Meldung den echten Wert).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; sid integer;
BEGIN
    SELECT id INTO sid FROM sources WHERE short_code = 'DDR';
    IF sid IS NULL THEN RAISE EXCEPTION 'Vorher: keine Quelle DDR in sources – Abbruch'; END IF;
    PERFORM set_config('ddr.sid', sid::text, true);
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'DDR successor %';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Eintrag/Einträge „DDR successor“ – Abbruch', n; END IF;
    -- Die Zahlen der Beschreibung gelten nur für diesen Tabellenstand
    SELECT count(*) INTO n FROM international.diplomatic_representation;
    IF n <> 432645 THEN RAISE EXCEPTION 'Vorher: % Zeilen statt 432645 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_representation
     WHERE sending_name IN ('Czechoslovakia', 'Yugoslavia') OR destination_name IN ('Czechoslovakia', 'Yugoslavia');
    IF n <> 8653 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit Czechoslovakia/Yugoslavia statt 8653 – Abbruch', n; END IF;
    -- Zuordnung wie im Befund: Czechoslovakia → 203, Yugoslavia → 688
    SELECT count(*) INTO n FROM international.diplomatic_representation
     WHERE (sending_name = 'Czechoslovakia' AND sending_iso <> '203')
        OR (destination_name = 'Czechoslovakia' AND destination_iso <> '203')
        OR (sending_name = 'Yugoslavia' AND sending_iso <> '688')
        OR (destination_name = 'Yugoslavia' AND destination_iso <> '688');
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit anderem iso als 203/688 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('ddr.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, Tabelle 432645 Zeilen, 8653 betroffen, Quelle %', n, sid;
END $$;

INSERT INTO known_issues (scope, source_id, table_name, title, description, decision, decided_by)
VALUES (
    'table', current_setting('ddr.sid')::integer, 'international.diplomatic_representation',
    'DDR successor mapping: Czechoslovakia rows on Czechia (203), Yugoslavia rows on Serbia (688)',
    'CAUTION. Checked 2026-11-30: the loader maps the historical states to a successor (OVERRIDES in src/ci/loader/ddr.py): Czechoslovakia (1960–1992) is stored under 203 (Czechia), Yugoslavia (1960–1991) under 688 (Serbia), 8,653 rows in total (sender or destination). '
    || 'This is a decision of the loader, not of the source, and contradicts the project rule of 2026-11-15 to drop historical states until they are loaded as own units (path A, CI-105). '
    || 'The year ranges do not overlap with Czech Republic (1993–) and Serbia (2007–), so no values were overwritten; Serbia and Montenegro (1992–2006) is missing, Serbia has a gap 1992–2006. '
    || 'For Czechia before 1993 and Serbia before 1992, filter on sending_name/destination_name. All 432,645 rows match the source in all four values. '
    || '— ACCEPTED for DB v1.0, nothing deleted; loader is blocked (CI-172); fix in the rebuild after v1.0.',
    'accepted', 'julian'
);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'DDR successor %' AND decision = 'accepted';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: % Einträge statt 1 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('ddr.vorher')::integer + 1 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 1 – Abbruch', n; END IF;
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
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, scope, source_id, decision, left(title, 90) AS titel FROM known_issues WHERE title LIKE 'DDR successor %';"
