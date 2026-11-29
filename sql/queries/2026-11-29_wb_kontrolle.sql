-- WB-Kontrollzahlen vor und nach dem Neuladen (CI-106). Nur lesend.
-- Aufruf (Shell, Repo-Wurzel):
--   scripts/db_lesen.sh -f sql/queries/2026-11-29_wb_kontrolle.sql > reports/2026-11-29_wb_kontrolle_vorher.txt 2>&1
-- Nach dem Laden dieselbe Datei nach …_nachher.txt; der Vergleich beider Dateien ist die Kontrolle.

-- 1. Gesamt: Codes, Werte, Länder, Jahre, Nullwerte (Quelle WB)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT count(DISTINCT i.indicator_code)                         AS codes,
       count(*)                                                 AS werte,
       count(DISTINCT i.iso_numeric)                            AS laender,
       min(i.time_period) FILTER (WHERE i.time_period ~ '^[0-9]{4}$') AS erstes_jahr,
       max(i.time_period) FILTER (WHERE i.time_period ~ '^[0-9]{4}$') AS letztes_jahr,
       count(*) FILTER (WHERE i.value = 0)                      AS nullwerte,
       count(*) FILTER (WHERE i.time_period !~ '^[0-9]{4}$')       AS nicht_jahr
FROM indicators i JOIN wb ON i.source_id = wb.id;

-- 2. Metadaten: WB-Codes nach Status, und wie viele davon Werte haben
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT m.status,
       count(*)                                                  AS codes,
       count(*) FILTER (WHERE EXISTS (SELECT 1 FROM indicators i
                                      WHERE i.indicator_code = m.indicator_code
                                        AND i.source_id = m.source_id)) AS mit_werten
FROM indicator_metadata m JOIN wb ON m.source_id = wb.id
GROUP BY m.status ORDER BY m.status;

-- 3. WB:-Codes, deren Werte NICHT unter der Quelle WB stehen (z. B. über OWID)
SELECT i.indicator_code, s.short_code, count(*) AS werte
FROM indicators i JOIN sources s ON s.id = i.source_id
WHERE i.indicator_code LIKE 'WB:%' AND s.short_code <> 'WB'
GROUP BY 1, 2 ORDER BY 1;

-- 4. Kontrollländer: Werte und Codes je Land
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT c.iso_code_3, count(*) AS werte, count(DISTINCT i.indicator_code) AS codes,
       max(i.time_period) AS letztes_jahr
FROM indicators i JOIN wb ON i.source_id = wb.id
JOIN countries c ON c.iso_numeric = i.iso_numeric
WHERE c.iso_code_3 IN ('BOL', 'DEU', 'USA', 'JPN', 'NGA')
GROUP BY 1 ORDER BY 1;

-- 5. Je Code (Grundlage für den Vergleich vorher/nachher)
WITH wb AS (SELECT id FROM sources WHERE short_code = 'WB')
SELECT i.indicator_code, count(*) AS werte, count(DISTINCT i.iso_numeric) AS laender,
       min(i.time_period) AS von, max(i.time_period) AS bis,
       count(*) FILTER (WHERE i.value = 0) AS nullwerte,
       round(sum(i.value)::numeric, 2) AS summe
FROM indicators i JOIN wb ON i.source_id = wb.id
GROUP BY 1 ORDER BY 1;
