-- =====================================================================
-- ENTWURF (Claude, 30.11.2026) – GBIF für v1.0 auf deprecated (Entscheidung Julian 30.11., 02:16: „GBIF deprecated.
-- Neu laden muss leider sein“). GBIF wird neu aufgesetzt, die Loader sind seit 29.11. entfernt (CI-192).
-- Setzt alle aktiven GBIF:-Codes auf deprecated und legt 1 known_issue an. Werte bleiben (nichts gelöscht).
-- Erwartet laut Readiness 29.11./30.11.: 12 aktive GBIF-Codes, alle ohne description (R4.1). Weicht das ab: Abbruch.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Folge im Check: R4.1 −12; R5.3 (deprecated mit Werten, Info) steigt um die Zahl der GBIF-Codes mit Werten.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; o integer; liste text;
BEGIN
    SELECT count(*), count(*) FILTER (WHERE coalesce(trim(description), '') = ''),
           string_agg(indicator_code, ', ' ORDER BY indicator_code)
      INTO n, o, liste
      FROM indicator_metadata WHERE indicator_code LIKE 'GBIF:%' AND status = 'active';
    RAISE NOTICE 'Vorher: % aktive GBIF-Codes, davon % ohne description: %', n, o, liste;
    IF n <> 12 OR o <> 12 THEN RAISE EXCEPTION 'Vorher: erwartet 12 aktive GBIF-Codes ohne description – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'GBIF: deprecated until rebuild (CI-192)';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: known_issue existiert schon – schon gelaufen?'; END IF;
END $$;

UPDATE indicator_metadata SET status = 'deprecated'
 WHERE indicator_code LIKE 'GBIF:%' AND status = 'active';

INSERT INTO known_issues (scope, source_id, title, description, decision)
SELECT 'source', id, 'GBIF: deprecated until rebuild (CI-192)',
       'All GBIF codes are deprecated for DB v1.0 (decision Julian 2026-11-30) and must not be used. The loaders were removed on 2026-11-29 because GBIF is rebuilt after v1.0 (CI-192); known problem of the old load: the value for 2024 is the sum over all years (former CI-90). The values stay in the DB until the rebuild replaces them.',
       'accepted'
  FROM sources WHERE short_code = 'GBIF';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code LIKE 'GBIF:%' AND status = 'active';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % aktive GBIF-Codes', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'GBIF: deprecated until rebuild (CI-192)';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: known_issue fehlt (Quelle GBIF in sources?)'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 0 aktive GBIF-Codes, 1 known_issue';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT status, count(*) FROM indicator_metadata WHERE indicator_code LIKE 'GBIF:%' GROUP BY 1;"
