-- WB vor dem Sekretär-Lauf: Stand der Metadaten nach dem Neuladen (CI-106, CI-109). Nur lesend.
-- Entwurf Claude 30.11.2026. Aufruf (Shell, Repo-Wurzel):
--   scripts/db_lesen.sh -f sql/queries/2026-11-30_wb_vor_sekretaer.sql > reports/2026-11-30_wb_vor_sekretaer.txt 2>&1
-- Erwartung laut reports/2026-11-29_wb_metadaten_nachher.txt: 253 Codes, 251 mit metadata_reviewed_at,
-- ohne: WB:poverty_3_day (deprecated) und WB:SI.POV.DDAY. Jede Abweichung ist ein Befund.

-- 1. Überblick je Status: wie viele Codes, wie viele ohne Freigabe, ohne Beschreibung, ohne key_info
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT m.status,
       count(*)                                                        AS codes,
       count(*) FILTER (WHERE m.metadata_reviewed_at IS NULL)          AS ohne_freigabe,
       count(*) FILTER (WHERE coalesce(trim(m.description), '') = '')  AS ohne_description,
       count(*) FILTER (WHERE m.key_info IS NULL)                      AS ohne_key_info,
       count(*) FILTER (WHERE coalesce(trim(m.producer_definition), '') = '') AS ohne_producer_def,
       max(m.metadata_reviewed_at)::date                               AS letzte_freigabe
FROM indicator_metadata m JOIN wb ON m.source_id = wb.id
GROUP BY m.status ORDER BY m.status;

-- 2. Codes ohne Freigabe, mit den Texten (was der Sekretär noch beschreiben müsste)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT m.indicator_code, m.status, m.name, m.description,
       array_to_string(m.key_info, ' | ') AS key_info, m.value_labels
FROM indicator_metadata m JOIN wb ON m.source_id = wb.id
WHERE m.metadata_reviewed_at IS NULL
ORDER BY m.indicator_code;

-- 3. Freigegebene Texte, die auf einen alten Stand zeigen könnten (alte Armutsgrenze, alter Ladezeitraum, alte Loader)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB'),
t AS (
  SELECT m.indicator_code,
         concat_ws(' | ', m.description, array_to_string(m.key_info, ' | '), m.value_labels) AS txt
  FROM indicator_metadata m JOIN wb ON m.source_id = wb.id
  WHERE m.status = 'active')
SELECT indicator_code,
       txt LIKE '%2.15%'                                        AS armutsgrenze_215,
       (txt LIKE '%2000–2024%' OR txt LIKE '%2000-2024%')        AS zeitraum_alt,
       (txt ILIKE '%pipeline%' OR txt ILIKE '%load_wb%')         AS loader_alt,
       left(txt, 160)                                            AS anfang
FROM t
WHERE txt LIKE '%2.15%' OR txt LIKE '%2000–2024%' OR txt LIKE '%2000-2024%'
   OR txt ILIKE '%pipeline%' OR txt ILIKE '%load_wb%'
ORDER BY 1;

-- 4. known_issue 5 (EG.ELC.RNWX.ZS: 268 negative Werte, 56 Länder, min -71,06) wurde am alten Stand 2000–2024 gezählt.
--    Gilt die Zahl nach dem Laden ab 1960 noch?
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT count(*) AS negative_werte, count(DISTINCT i.iso_numeric) AS laender, min(i.value) AS minimum,
       min(i.time_period) AS von, max(i.time_period) AS bis
FROM indicators i JOIN wb ON i.source_id = wb.id
WHERE i.indicator_code = 'WB:EG.ELC.RNWX.ZS' AND i.value < 0;

-- 5. Zahlen für die Kasten-Zeile "Bei uns" (Gegenprobe zum Kasten des neuen Laufs)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT count(DISTINCT i.indicator_code) AS codes, count(*) AS werte, count(DISTINCT i.iso_numeric) AS laender,
       min(i.time_period) AS von, max(i.time_period) AS bis
FROM indicators i JOIN wb ON i.source_id = wb.id;
