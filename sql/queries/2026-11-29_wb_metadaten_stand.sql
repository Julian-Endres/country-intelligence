-- WB-Metadaten: Stand vor der Metadaten-Migration (CI-80, CI-109, CI-106). Nur lesend.
-- Aufruf (Shell, Repo-Wurzel):
--   scripts/db_lesen.sh -f sql/queries/2026-11-29_wb_metadaten_stand.sql > reports/2026-11-29_wb_metadaten_stand.txt 2>&1
-- Eine Zeile je WB-Code, Felder mit | getrennt (für die Auswertung per Skript).
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT concat_ws('|',
         m.indicator_code,
         m.status,
         coalesce(m.scale_type, '-'),
         CASE WHEN m.unit IS NULL THEN '<NULL>' WHEN trim(m.unit) = '' THEN '<LEER>' ELSE m.unit END,
         CASE WHEN coalesce(trim(m.producer_definition), '') = '' THEN 'pd_leer' ELSE 'pd_da' END,
         CASE WHEN coalesce(trim(m.description), '') = '' THEN 'desc_leer' ELSE 'desc_da' END,
         coalesce(m.loader_script, '-'),
         coalesce(m.metadata_reviewed_at::date::text, '-'),
         replace(m.name, '|', '/')) AS zeile
FROM indicator_metadata m JOIN wb ON m.source_id = wb.id
ORDER BY m.indicator_code;

-- known_issues, die WB schon betreffen (nicht doppelt anlegen)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT k.id, k.scope, k.indicator_code, k.title, k.decision
FROM known_issues k, wb
WHERE k.source_id = wb.id OR k.indicator_code LIKE 'WB:%'
ORDER BY k.id;
