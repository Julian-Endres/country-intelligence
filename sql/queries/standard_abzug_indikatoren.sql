-- Standard-Abzug Indikatoren (E10, 05.12.2026): eine Zeile je aktivem Indikator mit Metadaten, Quelle,
-- Abdeckung, Fokusländern und offenen known_issues. Gemeinsame Grundlage für Datenkarte (scripts/datenkarte.py),
-- PDF-Karten je Domain und Übersichtsseite (CI-232). Nur lesend. Nicht nach Domain gefiltert:
-- Wer eine Domain braucht, filtert das Ergebnis (WHERE domain = '...' um die ganze Abfrage).
--
-- Herkunft: reports/gesundheit/2026-12-04_salud_indicadores.sql, erweitert um:
--   - Fokusländer DEU, ARG, BOL, COL, MEX, PER: letztes Jahr je Land (CI-95: letzter Wert je Land, nicht global).
--   - offene known_issues mit Titel, nicht nur Anzahl; dazu known_issues der ganzen Quelle (scope source).
--   - key_info in drei Teilen (Lehre aus dem Gesundheits-PDF 04.12.):
--       key_info_quelle   Aussagen der Quelle (ohne „Note:“),
--       key_info_hinweis  „Note:“-Zeilen = Lesehinweise des Projekts (Vergleichbarkeit, Bedeutung von time_period,
--                         Basisjahr). Für Analysen das Wichtigste; das PDF hat sie ganz weggelassen (470 von 517).
--       key_info_intern   Zeilen zu Loader, known_issues, DB („interne Notizen“), nicht für Außenstehende.
--   - reference ohne Loader-Teil (reference_extern), loader_script bleibt eigene Spalte.
--   - Anteil Werte mit obs_status <> 'A' (Schätzung, Prognose usw.; Legende fehlt noch, CI-247).
--
-- Fallen, die diese Abfrage schon abfängt:
--   - Pflichtfilter status = 'active' (deprecated Codes haben noch Werte in indicators).
--   - Abdeckung aus indicator_coverage (materialisierte Sicht): nach jeder Migration erst
--     REFRESH MATERIALIZED VIEW indicator_coverage, sonst alte Zahlen. Spalte coverage_stand zeigt den Stand.
--   - Nicht v_country_coverage (zählt Werte statt Indikatoren, CI-166).
--   - time_period ist Text: Jahre nur über das Muster ^-?[0-9]+$ als Zahl.
--
-- Aufruf (Shell, Repo-Ordner):  scripts/db_lesen.sh -f sql/queries/standard_abzug_indikatoren.sql
-- In Python: ci.gemeinsam.abzug.lade_indikatoren()
WITH fokus(iso_numeric, iso3) AS (
    VALUES ('276', 'DEU'), ('032', 'ARG'), ('068', 'BOL'), ('170', 'COL'), ('484', 'MEX'), ('604', 'PER')
),
fokus_jahr AS (            -- letztes Jahr je Code und Fokusland
    SELECT i.indicator_code, f.iso3, max(i.time_period::int) AS letztes_jahr
      FROM indicators i
      JOIN fokus f ON f.iso_numeric = i.iso_numeric
     WHERE i.time_period ~ '^-?[0-9]+$'
     GROUP BY i.indicator_code, f.iso3
),
fokus_code AS (
    SELECT indicator_code,
           count(*) AS fokus_n,
           jsonb_object_agg(iso3, letztes_jahr ORDER BY iso3) AS fokus_letztes_jahr
      FROM fokus_jahr
     GROUP BY indicator_code
),
status_anteil AS (         -- Anteil Werte, die nicht als normaler Wert geliefert sind
    SELECT indicator_code,
           round(100.0 * count(*) FILTER (WHERE obs_status IS DISTINCT FROM 'A') / count(*), 1) AS anteil_nicht_a,
           string_agg(DISTINCT obs_status::text, '' ORDER BY obs_status::text) AS obs_status_werte
      FROM indicators
     GROUP BY indicator_code
),
ki_code AS (
    SELECT indicator_code, count(*) AS ki_offen,
           jsonb_agg(jsonb_build_object('id', id, 'titel', title, 'entscheidung', decision) ORDER BY id) AS ki_titel
      FROM known_issues
     WHERE resolved_at IS NULL AND indicator_code IS NOT NULL
     GROUP BY indicator_code
),
ki_quelle AS (
    SELECT source_id, count(*) AS ki_quelle_offen,
           jsonb_agg(jsonb_build_object('id', id, 'titel', title, 'entscheidung', decision) ORDER BY id) AS ki_quelle_titel
      FROM known_issues
     WHERE resolved_at IS NULL AND indicator_code IS NULL AND table_name IS NULL AND source_id IS NOT NULL
     GROUP BY source_id
)
SELECT m.domain, m.category, m.dimension, m.indicator_code, m.name,
       s.short_code AS quelle, s.name AS quelle_name, s.publisher, s.url AS quelle_url,
       s.loaded_version, s.loaded_at::date AS geladen_am, s.update_frequency, s.license, s.citation, s.notion_url,
       m.unit, m.scale_type, m.scale_min, m.scale_max, m.direction, m.temporal_type, m.data_origin,
       m.description, m.producer_definition, m.value_labels, m.keywords,
       ARRAY(SELECT k FROM unnest(m.key_info) k
              WHERE k !~* '^note:' AND k !~* 'loader|known_issues|our database|our loader|[[:<:]]CI-[0-9]|bei uns|earlier loads') AS key_info_quelle,
       ARRAY(SELECT k FROM unnest(m.key_info) k
              WHERE k ~* '^note:' AND k !~* 'loader|known_issues|our database|our loader|[[:<:]]CI-[0-9]|bei uns|earlier loads') AS key_info_hinweis,
       ARRAY(SELECT k FROM unnest(m.key_info) k
              WHERE k ~* 'loader|known_issues|our database|our loader|[[:<:]]CI-[0-9]|bei uns|earlier loads') AS key_info_intern,
       trim(regexp_replace(coalesce(m.reference, ''), ';[[:space:]]*loader[[:>:]].*$', '', 'i')) AS reference_extern,
       m.reference, m.loader_script, m.metadata_reviewed_at::date AS reviewt_am,
       cv.n_countries AS laender, cv.n_values AS werte, cv.first_year AS erstes_jahr, cv.last_year AS letztes_jahr,
       cv.n_periods AS perioden, cv.refreshed_at::date AS coverage_stand,
       coalesce(fc.fokus_n, 0) AS fokus_n, fc.fokus_letztes_jahr,
       sa.anteil_nicht_a, sa.obs_status_werte,
       coalesce(kc.ki_offen, 0) AS ki_offen, kc.ki_titel,
       coalesce(kq.ki_quelle_offen, 0) AS ki_quelle_offen, kq.ki_quelle_titel
  FROM indicator_metadata m
  JOIN sources s ON s.id = m.source_id
  LEFT JOIN indicator_coverage cv ON cv.indicator_code = m.indicator_code AND cv.source_id = m.source_id
  LEFT JOIN fokus_code fc ON fc.indicator_code = m.indicator_code
  LEFT JOIN status_anteil sa ON sa.indicator_code = m.indicator_code
  LEFT JOIN ki_code kc ON kc.indicator_code = m.indicator_code
  LEFT JOIN ki_quelle kq ON kq.source_id = m.source_id
 WHERE m.status = 'active'
 ORDER BY m.domain, m.category, m.dimension, s.short_code, m.indicator_code;
