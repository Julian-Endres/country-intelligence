-- Panel für das Aufhol-Screening (03.12.2026), nur lesend: Werte aller Länder je Jahr für Jahresreihen mit Länge.
-- Auswahl über Metadaten: aktiv, annual, >= 100 Länder, Reihe beginnt <= 1995 und reicht bis >= 2015.
-- Aufruf (Shell, Repo-Stamm):
--   psql -q --csv -X -d country_intelligence -f sql/queries/2026-12-03_panel_werte.sql > reports/suche/panel_werte.csv
SET default_transaction_read_only = on;
SELECT c.iso_code_3 AS iso3, i.indicator_code, i.time_period::int AS jahr, i.value, i.obs_status
FROM indicators i
JOIN countries c ON c.iso_numeric = i.iso_numeric
JOIN indicator_metadata m ON m.indicator_code = i.indicator_code AND m.status = 'active' AND m.temporal_type = 'annual'
JOIN indicator_coverage cv ON cv.indicator_code = i.indicator_code AND cv.source_id = i.source_id
WHERE i.time_period ~ '^[0-9]{4}$' AND i.value IS NOT NULL
  AND cv.n_countries >= 100 AND cv.first_year <= 1995 AND cv.last_year >= 2015
ORDER BY i.indicator_code, c.iso_code_3, jahr;
