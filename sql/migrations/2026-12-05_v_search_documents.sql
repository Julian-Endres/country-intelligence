-- =====================================================================
-- ENTWURF (Claude, 05.12.2026) – Suchsicht v_search_documents mit Quellname und Kürzel. Noch NICHT von Julian freigegeben.
-- Grund: Bedingung 4 der Keyword-Übergabe vom 03.12. (reports/suche/2026-12-03_keywords_uebergabe.md): Seit der
--   Keyword-Bereinigung (Migration 2026-12-03, 174 eigene Quellnamen entfernt) steht die Quelle nicht mehr in keywords.
--   Die Suche findet sie nur, wenn die Sicht Kürzel und Name der Quelle mitführt. Entscheidung E8 vom 05.12.
-- Inhalt: eine Zeile je aktivem Indikator (704 am 05.12.) und je aktiver relationaler Tabelle (17), jeweils mit
--   Quelle (short_code, name), Domain/Category/Dimension und zwei Suchtexten:
--     suchtext_kurz  Code, Name, Quelle, Keywords, Gliederung (stark gewichten)
--     suchtext_lang  Beschreibung und key_info (schwach gewichten)
--   Ranking und Begriffsebene kommen später (CI-26); diese Sicht ist nur die Textgrundlage.
-- Ändert nichts an Daten. Legt eine Sicht an und gibt ci_agent_readonly Leserecht.
-- Vorbedingung: Sicht existiert noch nicht (sonst Abbruch, kein CREATE OR REPLACE, damit nichts still überschrieben wird).
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Unabhängige Kontrolle nach dem COMMIT (lesend):
--   SELECT eintrag_typ, count(*), count(quelle) FROM v_search_documents GROUP BY 1;   erwartet indicator 704/704, relational_table 17/17
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF to_regclass('public.v_search_documents') IS NOT NULL THEN
        RAISE EXCEPTION 'Vorher: v_search_documents existiert schon – schon gelaufen? Abbruch';
    END IF;
END $$;

CREATE VIEW v_search_documents AS
SELECT 'indicator'::text AS eintrag_typ,
       m.indicator_code AS kennung,
       m.name,
       m.description,
       m.keywords,
       m.key_info,
       s.short_code AS quelle,
       s.name AS quelle_name,
       m.domain, m.category, m.dimension,
       NULL::text AS schema_name,
       concat_ws(' ', m.indicator_code, m.name, s.short_code, s.name,
                 array_to_string(m.keywords, ' '), m.domain, m.category, m.dimension) AS suchtext_kurz,
       concat_ws(' ', m.description, array_to_string(m.key_info, ' ')) AS suchtext_lang
  FROM indicator_metadata m
  JOIN sources s ON s.id = m.source_id
 WHERE m.status = 'active'
UNION ALL
SELECT 'relational_table', r.schema_name || '.' || r.table_name, r.table_name, r.description,
       NULL::text[], NULL::text[], s.short_code, s.name,
       r.domain, r.category, r.dimension, r.schema_name,
       concat_ws(' ', r.schema_name || '.' || r.table_name, s.short_code, s.name, r.domain, r.category, r.dimension, r.grain),
       r.description
  FROM relational_table_metadata r
  LEFT JOIN sources s ON s.id = r.source_id
 WHERE r.status = 'active';

COMMENT ON VIEW v_search_documents IS
  'Search text per active indicator and relational table, with source short_code and name (keywords no longer carry the own source since 2026-12-03). suchtext_kurz = strong fields, suchtext_lang = description and key_info.';

GRANT SELECT ON v_search_documents TO ci_agent_readonly;

SELECT eintrag_typ, count(*) AS zeilen, count(quelle) AS mit_quelle FROM v_search_documents GROUP BY 1 ORDER BY 1;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif
