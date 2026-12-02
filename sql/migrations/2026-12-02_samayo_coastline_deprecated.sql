-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – SAMAYO:coastline_km für v1.0 auf deprecated (letzter R4.1-Punkt). Noch NICHT von Julian freigegeben.
-- Grund: Der Fehler liegt in der Quelle, nicht im Loader (Backlog-Befund 28.11., am 02.12. erneut geprüft).
--   samayo/country-json, src/country-by-coastline.json speichert die CIA-Angaben mit Tausendertrennzeichen als
--   Kommazahl: Germany 2.389 (= 2.389 km), Canada 202.08 (= 202.080 km), United States 19.924, Japan 29.751.
--   Auch ganze Zahlen sind betroffen (India 7 = 7.000 km), echte Kommazahlen gibt es auch (Monaco 4.1 km).
--   Eine Rückrechnung nach Regel ist deshalb nicht möglich. 29 Einträge sind leer (u. a. Russia, France, South Korea).
--   Die GitHub-Datei vom 02.12. ist inhaltlich gleich mit data/reference/samayo_coastline.json (25.11.), Neuladen hilft nicht.
-- Der Loader (src/ci/loader/samayo/fakten.py) ist gesperrt (CI-172) und lädt den Code bei der Freigabe nicht mehr.
-- Werte bleiben in der DB, nichts gelöscht. Neuer Ladeweg (z. B. CIA World Factbook) nach v1.0.
-- Erwartet: genau 1 Code, active, ohne description (R4.1). Weicht das ab: Abbruch.
-- Folge im Check: R4.1 −1 (erwartet 0), R5.3 +1 (deprecated mit Werten, Info), R5.2 accepted +1.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; o integer; ki text;
BEGIN
    SELECT count(*), count(*) FILTER (WHERE coalesce(trim(description), '') = '')
      INTO n, o
      FROM indicator_metadata WHERE indicator_code = 'SAMAYO:coastline_km' AND status = 'active';
    RAISE NOTICE 'Vorher: % aktiver Code, davon % ohne description', n, o;
    IF n <> 1 OR o <> 1 THEN RAISE EXCEPTION 'Vorher: erwartet 1 aktiven Code SAMAYO:coastline_km ohne description – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE indicator_code = 'SAMAYO:coastline_km';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: es gibt schon % known_issue(s) zu SAMAYO:coastline_km – erst ansehen', n; END IF;
    SELECT string_agg(id || ': ' || title, ' | ' ORDER BY id) INTO ki
      FROM known_issues WHERE source_id = (SELECT id FROM sources WHERE short_code = 'SAMAYO');
    RAISE NOTICE 'Vorhandene SAMAYO-known_issues (bleiben): %', coalesce(ki, 'keine');
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'SAMAYO:coastline_km';
    RAISE NOTICE 'Werte dieses Codes in indicators (bleiben): %', n;
END $$;

UPDATE indicator_metadata SET status = 'deprecated'
 WHERE indicator_code = 'SAMAYO:coastline_km' AND status = 'active';

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', id, 'SAMAYO:coastline_km', 'SAMAYO: coastline_km deprecated, values wrong in source',
       'SAMAYO:coastline_km is deprecated for DB v1.0 and must not be used. The source file (samayo/country-json, country-by-coastline.json) stores coastline lengths with the thousands separator read as a decimal point: Germany 2.389 instead of 2,389 km, Canada 202.08 instead of 202,080 km, India 7 instead of 7,000 km. Some small values are correct decimals (Monaco 4.1 km), so the values cannot be corrected by a rule. 29 entries are empty, among them Russia, France and South Korea. The file on GitHub was unchanged on 2 Dec 2026. The old values stay in the DB. A new source for coastline length is planned after v1.0.',
       'accepted'
  FROM sources WHERE short_code = 'SAMAYO';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code = 'SAMAYO:coastline_km' AND status = 'active';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: Code noch active'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE indicator_code = 'SAMAYO:coastline_km';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: known_issue fehlt (Quelle SAMAYO in sources?)'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: Code deprecated, 1 known_issue';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT m.status, k.id, k.decision FROM indicator_metadata m LEFT JOIN known_issues k USING (indicator_code) WHERE m.indicator_code = 'SAMAYO:coastline_km';"
