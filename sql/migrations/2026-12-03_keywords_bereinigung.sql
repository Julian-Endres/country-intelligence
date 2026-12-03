-- ENTWURF, nicht getestet (keine Test-DB in der Cloud): Keyword-Bereinigung für die Suche (03.12.2026).
-- Bezug: reports/2026-12-03_metadaten_muster_suche.md, Abschnitt 2. Nur indicator_metadata.keywords.
-- Änderung ist an den Altwert gebunden: Ein Keyword wird nur geändert, wenn es noch so im Array steht.
-- metadata_reviewed_at bleibt unverändert (reine Schreibweise bzw. doppelte Quellnamen, keine inhaltliche Änderung).
--
-- Ablauf: docs/BEFEHLE.md Abschnitt 2 und 3 (Backup, dann Probelauf, dann COMMIT). Aus dem Repo-Stamm aufrufen,
-- die CSV liegt unter reports/suche/keywords_bereinigung.csv. Nach dem Prüfen ENTWURF_ aus dem Dateinamen entfernen.
-- Unabhängige Kontrolle nach dem COMMIT: sql/queries/2026-12-03_keywords_kontrolle.sql
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE kw_aenderung (indicator_code text, keyword_alt text, aktion text, keyword_neu text, grund text);
\copy kw_aenderung FROM 'reports/suche/keywords_bereinigung.csv' WITH (FORMAT csv, HEADER true)

-- Kontrolle vorher
SELECT 'vorher' AS stand, count(DISTINCT indicator_code) AS indikatoren, count(k) AS keyword_eintraege,
       count(DISTINCT k) AS verschiedene
FROM indicator_metadata, unnest(keywords) k WHERE status = 'active';

-- Jede CSV-Zeile muss genau einen Treffer im aktuellen Array haben, sonst Abbruch
DO $$
DECLARE n_csv int; n_treffer int;
BEGIN
  SELECT count(*) INTO n_csv FROM kw_aenderung;
  SELECT count(*) INTO n_treffer
  FROM kw_aenderung c
  JOIN indicator_metadata m ON m.indicator_code = c.indicator_code AND c.keyword_alt = ANY (m.keywords);
  IF n_csv <> n_treffer THEN
    RAISE EXCEPTION 'CSV-Zeilen % <> Treffer im Altwert %: Bestand hat sich seit dem Export geändert', n_csv, n_treffer;
  END IF;
END $$;

WITH neu AS (
  SELECT m.indicator_code,
         array_agg(CASE WHEN c.aktion = 'umbenennen' THEN c.keyword_neu ELSE u.k END ORDER BY u.ord)
           FILTER (WHERE c.aktion IS DISTINCT FROM 'entfernen') AS kws
  FROM indicator_metadata m
  CROSS JOIN LATERAL unnest(m.keywords) WITH ORDINALITY AS u(k, ord)
  LEFT JOIN kw_aenderung c ON c.indicator_code = m.indicator_code AND c.keyword_alt = u.k
  WHERE m.indicator_code IN (SELECT indicator_code FROM kw_aenderung)
  GROUP BY m.indicator_code
)
UPDATE indicator_metadata m SET keywords = neu.kws
FROM neu WHERE neu.indicator_code = m.indicator_code;

-- Kontrolle nachher (erwartet: Einträge sinken um die Zahl der Zeilen mit Aktion 'entfernen')
SELECT 'nachher' AS stand, count(DISTINCT indicator_code) AS indikatoren, count(k) AS keyword_eintraege,
       count(DISTINCT k) AS verschiedene
FROM indicator_metadata, unnest(keywords) k WHERE status = 'active';
SELECT aktion, count(*) AS csv_zeilen FROM kw_aenderung GROUP BY aktion;

-- Doppelte im selben Array (darf es nicht geben)
SELECT indicator_code FROM indicator_metadata
WHERE keywords IS NOT NULL AND cardinality(keywords) <> cardinality(ARRAY(SELECT DISTINCT unnest(keywords)));

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif
