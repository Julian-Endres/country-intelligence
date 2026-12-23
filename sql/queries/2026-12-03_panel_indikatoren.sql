-- Metadaten zu den Panel-Indikatoren (03.12.2026), nur lesend. Gleiche Auswahl wie panel_werte.sql.
-- Aufruf: psql -q --csv -X -d country_intelligence -f sql/queries/2026-12-03_panel_indikatoren.sql > reports/suche/panel_indikatoren.csv
SET default_transaction_read_only = on;
SELECT m.indicator_code, s.short_code AS quelle, m.name, m.domain, m.category, m.dimension, m.direction, m.scale_type, m.data_origin,
       cv.n_countries, cv.first_year, cv.last_year,
       (SELECT count(*) FROM known_issues k WHERE k.indicator_code = m.indicator_code AND k.resolved_at IS NULL) AS known_issues_offen
FROM indicator_metadata m
JOIN sources s ON s.id = m.source_id
JOIN indicator_coverage cv ON cv.indicator_code = m.indicator_code AND cv.source_id = m.source_id
WHERE m.status = 'active' AND m.temporal_type = 'annual'
  AND cv.n_countries >= 100 AND cv.first_year <= 1995 AND cv.last_year >= 2015
ORDER BY m.indicator_code;
