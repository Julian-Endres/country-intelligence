-- Metadaten-Export für die Vorarbeit Suchfunktion (03.12.2026), nur lesend.
-- Ein JSON-Dokument: alle Indikator-Metadaten mit Abdeckung und Fokusländern,
-- alle Quellen, alle relationalen Tabellen, known_issues je Code.
-- Aufruf (Shell, Repo-Stamm):
--   psql -d country_intelligence -X -A -t -f sql/queries/2026-12-03_metadaten_export.sql > reports/2026-12-03_metadaten_export.json 2>&1
BEGIN READ ONLY;
WITH fokus AS (
    SELECT i.indicator_code,
           count(*) FILTER (WHERE c.iso_code_3 = 'DEU') AS n_deu,
           count(DISTINCT c.iso_code_3) FILTER (WHERE c.iso_code_3 IN ('COL','PER','ARG','BOL','MEX')) AS n_latam_laender
    FROM indicators i
    JOIN countries c ON c.iso_numeric = i.iso_numeric
    WHERE c.iso_code_3 IN ('DEU','COL','PER','ARG','BOL','MEX')
    GROUP BY i.indicator_code
),
ki AS (
    SELECT indicator_code,
           count(*) AS n_known_issues,
           json_agg(json_build_object('id', id, 'decision', decision, 'title', title) ORDER BY id) AS known_issues
    FROM known_issues
    WHERE indicator_code IS NOT NULL
    GROUP BY indicator_code
)
SELECT json_build_object(
    'stand', now(),
    'indicators', (
        SELECT json_agg(row_to_json(x) ORDER BY x.indicator_code)
        FROM (
            SELECT m.*,
                   s.short_code AS source_short_code,
                   s.name AS source_name,
                   cov.n_values, cov.n_countries, cov.n_periods,
                   cov.first_year, cov.last_year, cov.refreshed_at AS coverage_refreshed_at,
                   f.n_deu, f.n_latam_laender,
                   ki.n_known_issues, ki.known_issues
            FROM indicator_metadata m
            LEFT JOIN sources s ON s.id = m.source_id
            LEFT JOIN indicator_coverage cov
                   ON cov.indicator_code = m.indicator_code AND cov.source_id = m.source_id
            LEFT JOIN fokus f ON f.indicator_code = m.indicator_code
            LEFT JOIN ki ON ki.indicator_code = m.indicator_code
        ) x
    ),
    'sources', (SELECT json_agg(row_to_json(s) ORDER BY s.id) FROM sources s),
    'tables', (SELECT json_agg(row_to_json(r) ORDER BY r.schema_name, r.table_name)
               FROM relational_table_metadata r),
    'known_issues_ohne_code', (
        SELECT json_agg(json_build_object('id', id, 'scope', scope, 'source_id', source_id,
                                          'table_name', table_name, 'decision', decision, 'title', title) ORDER BY id)
        FROM known_issues WHERE indicator_code IS NULL)
);
ROLLBACK;
