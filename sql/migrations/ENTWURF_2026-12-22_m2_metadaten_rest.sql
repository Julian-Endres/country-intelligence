-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – DB 1.5, M2: Metadaten-Rest
-- NICHT ausgeführt. Julian prüft und führt aus.
-- VORAUSSETZUNG: ENTWURF_2026-12-22_loader_script_alle.sql ist gelaufen (Teil B nimmt den Pfad aus loader_script).
--
-- LESEKARTE (fünf kleine Teile, keine Werte in indicators werden geändert)
-- A  obs_status bekommt eine Legende als Spaltenkommentar (CI-247). Belege: known_issues 10, 31, 104, 115; Zählung vom 22.12.
-- B  39 Codes nennen in reference noch alte Loader-Namen (load_….py, CI-201 Punkt 1, Kann-Paket K2). Ersetzt wird nur der Pfad,
--    durch den eigenen loader_script. HENLEY: classify() heißt im neuen Loader klasse().
-- C  Drei IMDB-Namen sagen „Produced“, gezählt werden aber Titel mit einer Fassung im Land (CI-195). Nur der Name ändert sich.
-- D  Suchhinweis Zentralasien: „Ursache ungeklärt“ → geklärt (CI-241): COLDAT führt nur europäische Kolonialmächte, Russland nicht.
-- E  Sicht public.v_country_coverage LÖSCHEN (CI-166). Julian 13.12., 18:09: „ja, auch löschen“, gilt nur für diese Sicht.
--    Liste: genau 1 Sicht. Nichts hängt an ihr (DROP ohne CASCADE bricht sonst ab). Rückweg: Definition am Ende dieser Datei.
-- NICHT dabei, weil schon richtig (nachgesehen 22.12.): MADDISON:pop Einheit („thousands of persons“), WHO:drug_deaths Name und key_info.
-- Danach von Hand: sql/schema.sql neu erzeugen, PROJECT_CONTEXT.md Z. 219, scripts/datenkarte.py Z. 320 und 322,
--    sql/queries/standard_abzug_indikatoren.sql Z. 21 (Hinweise auf Sicht und fehlende Legende), Datenkarte neu erzeugen.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE m2_ref ON COMMIT DROP AS
SELECT indicator_code, reference AS alt, loader_script FROM indicator_metadata WHERE reference ~ 'load_[a-z_0-9]+\.py';

DO $$
DECLARE n integer; k integer;
BEGIN
    SELECT count(*), count(*) FILTER (WHERE coalesce(trim(loader_script), '') = '') INTO n, k FROM m2_ref;
    IF n <> 39 THEN RAISE EXCEPTION 'Vorher: % Codes mit altem Loader-Namen statt 39 – Abbruch', n; END IF;
    IF k <> 0 THEN RAISE EXCEPTION 'Vorher: % der 39 Codes ohne loader_script. Zuerst ENTWURF_2026-12-22_loader_script_alle.sql ausführen – Abbruch', k; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code IN ('IMDB:movies','IMDB:tvseries','IMDB:total') AND name LIKE 'IMDb – % Produced';
    IF n <> 3 THEN RAISE EXCEPTION 'Vorher: % IMDB-Namen mit „Produced“ statt 3 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM search_topic_tables WHERE topic_id = 'T_ZENTRALASIEN' AND table_name = 'colonial_history' AND limit_note_de = 'Ursache ungeklärt';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: Suchhinweis Zentralasien nicht wie erwartet – Abbruch'; END IF;
    SELECT count(*) INTO n FROM pg_views WHERE viewname = 'v_country_coverage' AND schemaname = 'public';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: Sicht v_country_coverage nicht gefunden – Abbruch'; END IF;
    IF EXISTS (SELECT 1 FROM indicators WHERE obs_status IS NULL OR obs_status NOT IN ('A','B','E','F','I','U','X')) THEN
        RAISE EXCEPTION 'Vorher: obs_status enthält einen Wert ohne Legende – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle vorher ok: 39 Codes, 3 IMDB-Namen, 1 Suchhinweis, 1 Sicht';
END $$;

-- A Legende
COMMENT ON COLUMN public.indicators.obs_status IS
'Kennzeichen des Werts, wie von der Quelle geliefert; leer wird zu A (P18). Die Bedeutung hängt an der Quelle:
A = normaler Wert oder kein Kennzeichen (bei FAO_LAND: amtlicher Wert; bei ILO mehrdeutig: „adjusted“ oder kein Kennzeichen, known_issue 31).
E = Schätzung (FAO_FOOD und FAO_FOOD_GRP: alle Werte der Ausgabe 23.11.2026, known_issue 115; GHI: „<5“ als 2,5 gespeichert, known_issue 10; FAO_LAND: 1 Wert).
I = von der FAO ergänzt (imputiert), nur FAO_LAND, known_issue 104.
X = Wert einer anderen internationalen Organisation, nur FAO_LAND.
B = Bruch in der Zeitreihe, nur ILO. U = unzuverlässig, nur ILO.
F = Prognose, von uns gesetzt, nur ILO (HOW_2TOT 2026 und 2027).
A heißt nicht „gemessen“: Viele Quellen schätzen oder modellieren, ohne es zu kennzeichnen (siehe indicator_metadata.data_origin). Nur amtliche oder unmarkierte Werte: obs_status = ''A''. Stand 22.12.2026 (CI-247).';

-- B Loader-Namen in reference
UPDATE indicator_metadata m
SET reference = regexp_replace(
                  regexp_replace(
                    regexp_replace(m.reference, 'load_un_voting\.py \(scripts/pipeline/international\)', m.loader_script),
                  'scripts/pipeline/[a-z_]+/load_[a-z_0-9]+\.py', m.loader_script),
                'load_national_dishes\.py', m.loader_script)
FROM m2_ref r WHERE r.indicator_code = m.indicator_code;
UPDATE indicator_metadata SET reference = replace(reference, 'classify()', 'klasse()')
WHERE indicator_code LIKE 'HENLEY:%' AND reference LIKE '%classify()%';

-- C IMDB-Namen
UPDATE indicator_metadata
SET name = CASE indicator_code WHEN 'IMDB:movies'   THEN 'IMDb – Movies with a Release Version in the Country'
                               WHEN 'IMDB:tvseries' THEN 'IMDb – TV Series with a Release Version in the Country'
                               WHEN 'IMDB:total'    THEN 'IMDb – All Titles with a Release Version in the Country' END
WHERE indicator_code IN ('IMDB:movies','IMDB:tvseries','IMDB:total');

-- D Suchhinweis
UPDATE search_topic_tables
SET limit_note_de = 'COLDAT führt nur europäische Kolonialmächte, Russland gehört nicht dazu'
WHERE topic_id = 'T_ZENTRALASIEN' AND table_name = 'colonial_history';

-- E Sicht löschen (ohne CASCADE)
DROP VIEW public.v_country_coverage;

DO $$
DECLARE n integer; t text;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE reference ~ 'load_[a-z_0-9]+\.py' OR reference LIKE '%scripts/pipeline%' OR (indicator_code LIKE 'HENLEY:%' AND reference LIKE '%classify()%');
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % Codes mit altem Loader-Namen – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM m2_ref r JOIN indicator_metadata m USING (indicator_code) WHERE position(m.loader_script IN m.reference) > 0;
    IF n <> 39 THEN RAISE EXCEPTION 'Nachher: % von 39 Codes nennen den neuen Pfad – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE name LIKE 'IMDb – % Produced';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % IMDB-Namen mit „Produced“ – Abbruch', n; END IF;
    IF to_regclass('public.v_country_coverage') IS NOT NULL THEN RAISE EXCEPTION 'Nachher: Sicht noch da – Abbruch'; END IF;
    SELECT col_description('public.indicators'::regclass, attnum) INTO t FROM pg_attribute WHERE attrelid = 'public.indicators'::regclass AND attname = 'obs_status';
    IF t NOT LIKE '%CI-247%' THEN RAISE EXCEPTION 'Nachher: Legende fehlt – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 39 Pfade ersetzt, 3 Namen, 1 Hinweis, Legende gesetzt, Sicht gelöscht';
END $$;

-- Zum Ansehen im Probelauf: je Loader ein Beispiel vorher und nachher
SELECT DISTINCT ON (r.loader_script) r.indicator_code, r.alt, m.reference AS neu
FROM m2_ref r JOIN indicator_metadata m USING (indicator_code) ORDER BY r.loader_script, r.indicator_code;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Rückweg für Teil E (Definition aus dem Dump vom 22.12.):
--   CREATE VIEW public.v_country_coverage AS
--   SELECT c.name, c.region, c.subregion, count(i.indicator_code) AS anzahl_indikatoren,
--          string_agg(i.indicator_code::text, ', '::text) AS vorhandene_indikatoren
--   FROM countries c LEFT JOIN indicators i ON c.iso_numeric = i.iso_numeric
--   GROUP BY c.name, c.region, c.subregion ORDER BY count(i.indicator_code) DESC;
--   GRANT SELECT ON public.v_country_coverage TO ci_agent_readonly;
