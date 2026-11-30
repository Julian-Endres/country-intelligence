-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – CI-206: DASID als known_issue (Tabelle international.diplomatic_relations)
-- Julian 30.11.: Loader sperren und Befund dokumentieren, nichts löschen; Neuaufbau nach v1.0.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Fügt genau 1 Zeile in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Beleg zu den Zahlen: reports/2026-11-30_ci204_leitfaeden_pruefung.md, Abschnitt 3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE id = 147 AND short_code = 'DASID';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: sources 147 ist nicht DASID – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE source_id = 147 OR title LIKE 'CI-206 %' OR table_name = 'international.diplomatic_relations';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Eintrag/Einträge zu DASID – Abbruch', n; END IF;
    -- Die Zahlen der Beschreibung gelten nur für diesen Tabellenstand
    SELECT count(*) INTO n FROM international.diplomatic_relations;
    IF n <> 1165894 THEN RAISE EXCEPTION 'Vorher: % Zeilen statt 1165894 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_relations WHERE '585' IN (source_iso, target_iso);
    IF n <> 12775 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit 585 statt 12775 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_relations WHERE '882' IN (source_iso, target_iso);
    IF n <> 12775 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit 882 statt 12775 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_relations WHERE '275' IN (source_iso, target_iso);
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit 275 statt 0 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_relations WHERE '504' IN (source_iso, target_iso);
    IF n <> 2 THEN RAISE EXCEPTION 'Vorher: % Zeilen mit 504 statt 2 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM international.diplomatic_relations WHERE source_iso = target_iso;
    IF n <> 182 THEN RAISE EXCEPTION 'Vorher: % Selbstpaare statt 182 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('ci206.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, Tabelle 1165894 Zeilen', n;
END $$;

INSERT INTO known_issues (scope, source_id, table_name, title, description, decision, decided_by)
VALUES (
    'table', 147, 'international.diplomatic_relations',
    'CI-206 diplomatic_relations (DASID): wrong country codes in source, Palau holds Palestine''s rows, Morocco missing',
    'CAUTION, rows still wrong. Checked 2026-11-30 against DASID.zip: the source columns iso3_src/iso3_tgt are faulty, the loader matched on them and kept only the first row per source, target and year (ON CONFLICT DO NOTHING); all 1,165,894 rows equal that first row. '
    || 'All 12,775 rows involving 585 (Palau) are Palestine''s rows (2,086 differ from Palau''s own values); Palestine (275) has no rows. '
    || 'All 12,775 rows involving 882 (Samoa) are American Samoa''s rows (202 differ). '
    || '887 (Yemen): 2,555 rows are Yemen Arab Republic rows (97 differ from the rows for Yemen). '
    || '643 (Russia) and 688 (Serbia): predecessor states share the code, 35 rows each differ (self pairs). '
    || '182 self pairs: 147 from these code collisions, 35 (Republic of the Congo, all zero) already in the source. '
    || 'Missing: Morocco (month names as ISO3 code, only 2 rows), North Korea, Taiwan, Liechtenstein, Monaco, Andorra, former East Germany, former Czechoslovakia (empty code), Kosovo. '
    || 'Do not use rows involving 585 or 882. — ACCEPTED for DB v1.0 (2026-11-30, Julian), nothing deleted; loader src/ci/loader/dasid.py is blocked; rebuild after v1.0 from the source''s own codes (srcname/tgtname).',
    'accepted', 'julian'
);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'CI-206 %' AND source_id = 147 AND decision = 'accepted';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: % Einträge CI-206 statt 1 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('ci206.vorher')::integer + 1 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 1 – Abbruch', n; END IF;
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
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, scope, source_id, decision, left(title, 80) AS titel FROM known_issues WHERE source_id = 147;"
