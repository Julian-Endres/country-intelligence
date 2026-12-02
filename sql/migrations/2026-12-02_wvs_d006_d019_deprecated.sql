-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – WVS:D006 und WVS:D019 für v1.0 auf deprecated (CI-160). Noch NICHT von Julian freigegeben.
-- Grund (Vorprüfung 29.11. und Kopf von src/ci/loader/wvs.py): In der Rohdatei sind D006/D019 nur 0/1-codiert und nur
-- 1981–2004, die Bedeutung von 1 ist nicht belegt (Codebook-PDF ist 1 Byte groß). Die geladenen Namen
-- („Men Make Better Political Leaders“, „University More Important for Boy than Girl“) sind damit nicht belegt.
-- Der neue Loader lädt beide Codes nicht mehr (CODES_ALT_NICHT_MEHR). Werte bleiben in der DB, nichts gelöscht.
-- Die Wave-7-Fragen liegen vermutlich in D059/D060 (1–4, 1995–2023, Schätzung); das Laden kommt nach v1.0 mit dem Codebook.
-- Erwartet: genau 2 Codes, beide active, beide ohne description (R4.1) und ohne unit (R4.2). Weicht das ab: Abbruch.
-- Folge im Check: R4.1 −2, R4.2 −2, R5.3 +2 (deprecated mit Werten, Info), R5.2 accepted +1.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; o integer; liste text;
BEGIN
    SELECT count(*), count(*) FILTER (WHERE coalesce(trim(description), '') = ''),
           string_agg(indicator_code, ', ' ORDER BY indicator_code)
      INTO n, o, liste
      FROM indicator_metadata WHERE indicator_code IN ('WVS:D006', 'WVS:D019') AND status = 'active';
    RAISE NOTICE 'Vorher: % aktive Codes, davon % ohne description: %', n, o, liste;
    IF n <> 2 OR o <> 2 THEN RAISE EXCEPTION 'Vorher: erwartet 2 aktive WVS-Codes ohne description – Abbruch'; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'WVS: D006 and D019 deprecated (CI-160)';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: known_issue existiert schon – schon gelaufen?'; END IF;
    SELECT count(*) INTO n FROM indicators WHERE indicator_code IN ('WVS:D006', 'WVS:D019');
    RAISE NOTICE 'Werte dieser beiden Codes in indicators (bleiben): %', n;
END $$;

UPDATE indicator_metadata SET status = 'deprecated'
 WHERE indicator_code IN ('WVS:D006', 'WVS:D019') AND status = 'active';

INSERT INTO known_issues (scope, source_id, title, description, decision)
SELECT 'source', id, 'WVS: D006 and D019 deprecated (CI-160)',
       'WVS:D006 and WVS:D019 are deprecated for DB v1.0 and must not be used. In the WVS time series file (v5.0) both variables are coded 0/1 only and cover 1981-2004; the meaning of the value 1 is not documented (the codebook could not be checked), so the names given at load time are not confirmed. The current WVS loader no longer loads them. The old values stay in the DB. The matching Wave 7 questions are probably D059 and D060 (1-4 scale, 1995-2023); loading them is planned after v1.0.',
       'accepted'
  FROM sources WHERE short_code = 'WVS';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code IN ('WVS:D006', 'WVS:D019') AND status = 'active';
    IF n <> 0 THEN RAISE EXCEPTION 'Nachher: noch % aktive Codes', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'WVS: D006 and D019 deprecated (CI-160)';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: known_issue fehlt (Quelle WVS in sources?)'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 0 aktive Codes, 1 known_issue';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT indicator_code, status FROM indicator_metadata WHERE indicator_code IN ('WVS:D006','WVS:D019');"
