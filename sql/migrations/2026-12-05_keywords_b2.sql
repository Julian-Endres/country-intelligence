-- ENTWURF, nicht an einer Test-DB geprüft: 72 deutsche Alltags-Keywords für 56 Codes ergänzen (05.12.2026, Schritt B2 der Pilot-Suche).
-- Bezug: reports/suche/2026-12-05_B2_code_reihenfolge.md. Nur indicator_metadata.keywords, nur anhängen.
-- An den Altwert gebunden: Jede CSV-Zeile nennt das Keyword-Array, wie es am 05.12. um 19 Uhr stand ('NULL' = leer).
-- Steht ein Code anders in der DB, bricht die Migration ab. Ein Keyword, das schon im Array steht, bricht ebenfalls ab.
-- metadata_reviewed_at bleibt unverändert (Keywords sind Suchhilfe, keine Prüfung der Beschreibung).
--
-- Ablauf: docs/BEFEHLE.md Abschnitt 2 und 3 (Backup, dann Probelauf, dann COMMIT). Aus dem Repo-Stamm aufrufen,
-- die CSV liegt unter reports/suche/keywords_ergaenzung_B2_2026-12-05.csv. Nach dem Prüfen ENTWURF_ aus dem Dateinamen entfernen.
-- Unabhängige Kontrolle nach dem COMMIT: SELECT am Ende der Datei, einzeln ausführbar.
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE kw_neu (indicator_code text, keywords_alt text, keyword_neu text, grund text);
\copy kw_neu FROM 'reports/suche/keywords_ergaenzung_B2_2026-12-05.csv' WITH (FORMAT csv, HEADER true)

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

-- Kontrolle nachher: jeder Code hat genau so viele Keywords wie Altwert plus neue Zeilen, sonst Abbruch
DO $$
DECLARE n int;
BEGIN
  SELECT count(*) INTO n FROM (
    SELECT indicator_code, max(keywords_alt) AS alt, count(*) AS neu FROM kw_neu GROUP BY indicator_code) c
  JOIN indicator_metadata m USING (indicator_code)
  WHERE cardinality(m.keywords) <> coalesce(cardinality(nullif(c.alt, 'NULL')::text[]), 0) + c.neu;
  IF n > 0 THEN RAISE EXCEPTION '% Code(s) mit falscher Keyword-Zahl nach dem Update', n; END IF;
END $$;
SELECT 'nachher' AS stand, indicator_code, cardinality(keywords) AS n_keywords, keywords
FROM indicator_metadata WHERE indicator_code IN (SELECT indicator_code FROM kw_neu) ORDER BY indicator_code;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif

-- Unabhängige Kontrolle (einzeln, nach dem COMMIT): erwartet 58 Codes und 75 Treffer, denn 72 neue Keywords an 56 Codes
-- plus 3, die es vorher schon gab (GITOC:aml Geldwäsche, PWT:irr Kapital, WID:gdiincj992:p0p100 Umverteilung). Vorher: 3 Codes, 3 Treffer.
-- SELECT count(*) AS codes, sum(n) AS neue_keywords FROM (
--   SELECT indicator_code, count(*) AS n FROM indicator_metadata, unnest(keywords) k
--   WHERE k IN ('große Volkswirtschaft','Wirtschaft insgesamt','junge Leute','reichstes Prozent','Besitz der Reichsten','Bevölkerung wächst','seine Meinung sagen','Zugang zum Meer','verfügbares Wasser','Wasser zur Verfügung','früher','vor 100 Jahren','um 1900','Geld durch Tourismus','Urlaub im Ausland','verdient am Öl','festes Gehalt','Angestellte','Kapital','Konsum der Haushalte','konsumieren','Tiefe der Armut','wie tief','mehrdimensional arm','nach Steuern','korrupte Regierung','korrupte Beamte','Regeln für Unternehmen','Geld für das Militär','Zivilisten getötet','sich versammeln','Versammlungsfreiheit','Frauen im Beruf','Geldwäsche','vertrieben','innerhalb des Landes','Asylanträge','offene Asylverfahren','kehren zurück','zurückgekehrt','Ausländer','ohne Visum reisen','enthält sich','Mitglied','kultureller Einfluss','Medikamente gegen HIV','erfolgreich behandelt','betrinken','Städte wachsen','vom Land wegziehen','ziehen weg','vielfältig','Sprachenvielfalt','Leben frei gestalten','auf jemanden verlassen','Umverteilung','spenden','Naturerbestätten','Serien','Energie verbraucht','Solarstrom','Atomkraftwerke','landwirtschaftlich genutzt','Wasserfläche','regnet','Sonnenstunden','fliegen','Schifffahrt','angebunden','ausgebildet','Arbeitskräfte')
--   GROUP BY indicator_code) x;
