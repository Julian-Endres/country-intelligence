-- CI-81/CI-65: Stand relational_table_metadata (nur lesend, scripts/db_lesen.sh -f)
-- 1. Alle Einträge mit Quelle und allen Feldern
SELECT r.schema_name, r.table_name, s.short_code, r.status, r.data_type,
       r.domain, r.category, r.dimension, r.grain, r.join_keys, r.loader_script,
       r.metadata_reviewed_at, r.description
FROM relational_table_metadata r LEFT JOIN sources s ON s.id = r.source_id
ORDER BY 1, 2;

-- 2. Leere Felder je Spalte
SELECT count(*) AS eintraege,
       count(*) FILTER (WHERE coalesce(trim(description), '') = '') AS ohne_description,
       count(*) FILTER (WHERE source_id IS NULL) AS ohne_source,
       count(*) FILTER (WHERE coalesce(trim(grain), '') = '') AS ohne_grain,
       count(*) FILTER (WHERE coalesce(trim(join_keys), '') = '') AS ohne_join_keys,
       count(*) FILTER (WHERE coalesce(trim(loader_script), '') = '') AS ohne_loader,
       count(*) FILTER (WHERE coalesce(trim(data_type), '') = '') AS ohne_data_type,
       count(*) FILTER (WHERE coalesce(trim(domain), '') = '') AS ohne_domain
FROM relational_table_metadata;

-- 3. Tabellen ausserhalb public ohne Eintrag (R2.5) und Eintraege ohne Tabelle
SELECT 'ohne_eintrag' AS art, t.schemaname, t.relname FROM pg_stat_user_tables t
WHERE t.schemaname <> 'public'
  AND NOT EXISTS (SELECT 1 FROM relational_table_metadata r WHERE r.schema_name = t.schemaname AND r.table_name = t.relname)
UNION ALL
SELECT 'ohne_tabelle', r.schema_name, r.table_name FROM relational_table_metadata r
WHERE NOT EXISTS (SELECT 1 FROM pg_stat_user_tables t WHERE t.schemaname = r.schema_name AND t.relname = r.table_name);

-- 4. Zeilen je Tabelle (exakt)
SELECT 'politics.conflicts_state' AS t, count(*) FROM politics.conflicts_state
UNION ALL SELECT 'politics.conflicts_state_actors', count(*) FROM politics.conflicts_state_actors
UNION ALL SELECT 'politics.conflicts_nonstate', count(*) FROM politics.conflicts_nonstate
UNION ALL SELECT 'politics.conflicts_onesided', count(*) FROM politics.conflicts_onesided
UNION ALL SELECT 'politics.conflict_context', count(*) FROM politics.conflict_context
UNION ALL SELECT 'politics.marpor_elections', count(*) FROM politics.marpor_elections
UNION ALL SELECT 'politics.political_parties', count(*) FROM politics.political_parties
UNION ALL SELECT 'politics.constitutional_events', count(*) FROM politics.constitutional_events
UNION ALL SELECT 'politics.coups', count(*) FROM politics.coups
UNION ALL SELECT 'trade.trade_partners', count(*) FROM trade.trade_partners
UNION ALL SELECT 'international.diplomatic_relations', count(*) FROM international.diplomatic_relations
UNION ALL SELECT 'international.diplomatic_representation', count(*) FROM international.diplomatic_representation
UNION ALL SELECT 'international.colonial_history', count(*) FROM international.colonial_history
UNION ALL SELECT 'history.ethnic_groups', count(*) FROM history.ethnic_groups
UNION ALL SELECT 'culture.country_facts', count(*) FROM culture.country_facts
UNION ALL SELECT 'culture.national_dishes', count(*) FROM culture.national_dishes
UNION ALL SELECT 'biodiversity.species_occurrences', count(*) FROM biodiversity.species_occurrences;

-- 5. Was ist eine Zeile? Eindeutigkeit der vermuteten Schluessel (UCDP ohne UNIQUE in der DDL)
SELECT 'conflicts_state (conflict_id, year)' AS pruefung, count(*) AS zeilen,
       count(DISTINCT (conflict_id, year)) AS eindeutig FROM politics.conflicts_state
UNION ALL SELECT 'conflicts_state_actors (conflict_id, year, actor_name, actor_role)', count(*),
       count(DISTINCT (conflict_id, year, actor_name, actor_role)) FROM politics.conflicts_state_actors
UNION ALL SELECT 'conflicts_nonstate (conflict_id, year)', count(*),
       count(DISTINCT (conflict_id, year)) FROM politics.conflicts_nonstate
UNION ALL SELECT 'conflicts_onesided (conflict_id, year)', count(*),
       count(DISTINCT (conflict_id, year)) FROM politics.conflicts_onesided
UNION ALL SELECT 'conflicts_onesided (dyad_id, year)', count(*),
       count(DISTINCT (dyad_id, year)) FROM politics.conflicts_onesided;

-- 6. Format der Laenderspalten (Alpha-3 oder numerisch?) und Abgleich mit countries
SELECT 'conflicts_state.country_iso' AS spalte, min(country_iso), max(country_iso),
       count(DISTINCT country_iso) AS werte,
       count(DISTINCT country_iso) FILTER (WHERE country_iso IN (SELECT iso_code_3 FROM countries)) AS in_countries_alpha3
FROM politics.conflicts_state
UNION ALL SELECT 'conflict_context.country_iso', min(country_iso), max(country_iso), count(DISTINCT country_iso),
       count(DISTINCT country_iso) FILTER (WHERE country_iso IN (SELECT iso_code_3 FROM countries)) FROM politics.conflict_context
UNION ALL SELECT 'trade_partners.partner_iso', min(partner_iso), max(partner_iso), count(DISTINCT partner_iso),
       count(DISTINCT partner_iso) FILTER (WHERE partner_iso IN (SELECT iso_code_3 FROM countries)) FROM trade.trade_partners
UNION ALL SELECT 'diplomatic_relations.source_iso', min(source_iso), max(source_iso), count(DISTINCT source_iso),
       count(DISTINCT source_iso) FILTER (WHERE source_iso IN (SELECT iso_numeric FROM countries)) FROM international.diplomatic_relations
UNION ALL SELECT 'diplomatic_representation.sending_iso', min(sending_iso), max(sending_iso), count(DISTINCT sending_iso),
       count(DISTINCT sending_iso) FILTER (WHERE sending_iso IN (SELECT iso_numeric FROM countries)) FROM international.diplomatic_representation
UNION ALL SELECT 'colonial_history.colony_iso', min(colony_iso), max(colony_iso), count(DISTINCT colony_iso),
       count(DISTINCT colony_iso) FILTER (WHERE colony_iso IN (SELECT iso_numeric FROM countries)) FROM international.colonial_history;

-- 7. Spalten von countries (fuer join_keys)
SELECT column_name, data_type FROM information_schema.columns
WHERE table_schema = 'public' AND table_name = 'countries' ORDER BY ordinal_position;
