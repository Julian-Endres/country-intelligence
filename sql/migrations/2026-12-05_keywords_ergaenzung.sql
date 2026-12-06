-- ENTWURF, nicht an einer Test-DB geprüft: Keywords für 5 Codes ergänzen (4 haupt, 1 teil) (05.12.2026, Befund B der Pilot-Suche).
-- Bezug: reports/suche/2026-12-05_B_code_reihenfolge.md, Abschnitt Befunde. Nur indicator_metadata.keywords, nur anhängen.
-- An den Altwert gebunden: Jede CSV-Zeile nennt das Keyword-Array, wie es am 05.12. stand ('NULL' = leer).
-- Steht ein Code anders in der DB, bricht die Migration ab. Ein Keyword, das schon im Array steht, bricht ebenfalls ab.
-- metadata_reviewed_at bleibt unverändert (Keywords sind Suchhilfe, keine Prüfung der Beschreibung).
--
-- Ablauf: docs/BEFEHLE.md Abschnitt 2 und 3 (Backup, dann Probelauf, dann COMMIT). Aus dem Repo-Stamm aufrufen,
-- die CSV liegt unter reports/suche/keywords_ergaenzung_2026-12-05.csv. Nach dem Prüfen ENTWURF_ aus dem Dateinamen entfernen.
-- Unabhängige Kontrolle nach dem COMMIT: SELECT am Ende der Datei, einzeln ausführbar.
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE kw_neu (indicator_code text, keywords_alt text, keyword_neu text, grund text);
\copy kw_neu FROM 'reports/suche/keywords_ergaenzung_2026-12-05.csv' WITH (FORMAT csv, HEADER true)

-- Kontrolle vorher
SELECT 'vorher' AS stand, indicator_code, cardinality(keywords) AS n_keywords
FROM indicator_metadata WHERE indicator_code IN (SELECT indicator_code FROM kw_neu) ORDER BY indicator_code;

DO $$
DECLARE n int;
BEGIN
  -- jeder Code existiert, ist aktiv und steht noch auf dem Altwert
  SELECT count(*) INTO n FROM (SELECT DISTINCT indicator_code, keywords_alt FROM kw_neu) c
  LEFT JOIN indicator_metadata m ON m.indicator_code = c.indicator_code AND m.status = 'active'
  WHERE m.indicator_code IS NULL OR coalesce(m.keywords::text, 'NULL') <> c.keywords_alt;
  IF n > 0 THEN RAISE EXCEPTION '% Code(s) fehlen, sind inaktiv oder stehen nicht mehr auf dem Altwert', n; END IF;
  -- kein Keyword doppelt (weder im Altwert noch in der CSV)
  SELECT count(*) INTO n FROM kw_neu c JOIN indicator_metadata m USING (indicator_code)
  WHERE c.keyword_neu = ANY (coalesce(m.keywords, '{}'));
  IF n > 0 THEN RAISE EXCEPTION '% Keyword(s) stehen schon im Array', n; END IF;
  SELECT count(*) - count(DISTINCT (indicator_code, keyword_neu)) INTO n FROM kw_neu;
  IF n > 0 THEN RAISE EXCEPTION 'CSV enthält % doppelte Zeile(n)', n; END IF;
END $$;

WITH neu AS (
  SELECT indicator_code, array_agg(keyword_neu ORDER BY keyword_neu) AS kws FROM kw_neu GROUP BY indicator_code
)
UPDATE indicator_metadata m SET keywords = coalesce(m.keywords, '{}') || neu.kws
FROM neu WHERE neu.indicator_code = m.indicator_code;

-- Kontrolle nachher (erwartet: DDAY 6, milex_gdp 6, URB.TOTL.IN.ZS 8, 65UP.TO.ZS 9, TX.MNF.TECH.ZS.UN 7)
SELECT 'nachher' AS stand, indicator_code, cardinality(keywords) AS n_keywords, keywords
FROM indicator_metadata WHERE indicator_code IN (SELECT indicator_code FROM kw_neu) ORDER BY indicator_code;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif

-- Unabhängige Kontrolle (einzeln, nach dem COMMIT):
-- SELECT indicator_code, cardinality(keywords), keywords FROM indicator_metadata
-- WHERE indicator_code IN ('WB:SI.POV.DDAY','SIPRI:milex_gdp','WB:SP.URB.TOTL.IN.ZS','WB:SP.POP.65UP.TO.ZS','WB:TX.MNF.TECH.ZS.UN');
