-- Relationale Tabellen und Regionen: Stand für die Möglichkeitenkarte (03.12.2026), nur lesend.
-- Aufruf (Shell, Repo-Stamm):
--   psql -d country_intelligence -X -f sql/queries/2026-12-03_relational_stand.sql > reports/suche/2026-12-03_relational_stand.txt 2>&1
BEGIN READ ONLY;
\echo '== 1. Zeilen, Jahre, Länder je Tabelle'
SELECT 'trade.trade_partners' t, count(*) zeilen, min(year) von, max(year) bis, count(DISTINCT iso_numeric) laender FROM trade.trade_partners
UNION ALL SELECT 'trade.trade_products', count(*), min(year), max(year), count(DISTINCT iso_numeric) FROM trade.trade_products
UNION ALL SELECT 'international.diplomatic_relations', count(*), min(year), max(year), count(DISTINCT source_iso) FROM international.diplomatic_relations
UNION ALL SELECT 'international.diplomatic_representation', count(*), min(year), max(year), count(DISTINCT sending_iso) FROM international.diplomatic_representation
UNION ALL SELECT 'international.colonial_history', count(*), min(col_start_max), max(col_end_max), count(DISTINCT colony_iso) FROM international.colonial_history
UNION ALL SELECT 'history.ethnic_groups', count(*), min(year_from), max(year_to), count(DISTINCT iso_numeric) FROM history.ethnic_groups
UNION ALL SELECT 'politics.coups', count(*), min(year), max(year), count(DISTINCT iso_numeric) FROM politics.coups
UNION ALL SELECT 'politics.constitutional_events', count(*), min(year), max(year), count(DISTINCT iso_numeric) FROM politics.constitutional_events
UNION ALL SELECT 'politics.conflicts_state', count(*), min(year), max(year), count(DISTINCT country_iso) FROM politics.conflicts_state
UNION ALL SELECT 'politics.marpor_elections', count(*), min(extract(year FROM election_date))::int, max(extract(year FROM election_date))::int, NULL FROM politics.marpor_elections
UNION ALL SELECT 'culture.national_dishes', count(*), NULL, NULL, count(DISTINCT iso_numeric) FROM culture.national_dishes
UNION ALL SELECT 'biodiversity.species_occurrences', count(*), min(year), max(year), count(DISTINCT iso_numeric) FROM biodiversity.species_occurrences;

\echo '== 2. Handel: Partnerdaten, Fokusländer, China bei Afrika-Meldern'
SELECT flow_code, count(*) zeilen, count(DISTINCT partner_code) partner FROM trade.trade_partners GROUP BY 1 ORDER BY 1;
SELECT c.iso_code_3, count(*) zeilen, min(tp.year) von, max(tp.year) bis
FROM trade.trade_partners tp JOIN countries c ON c.iso_numeric = tp.iso_numeric
WHERE c.iso_code_3 IN ('DEU','COL','PER','ARG','BOL','MEX','CHN','URY') GROUP BY 1 ORDER BY 1;
SELECT count(DISTINCT tp.iso_numeric) AS afrika_melder_mit_china, min(tp.year) von, max(tp.year) bis
FROM trade.trade_partners tp JOIN countries c ON c.iso_numeric = tp.iso_numeric
WHERE c.region = 'Africa' AND (tp.partner_iso = 'CHN' OR tp.partner_name ILIKE 'China%');
SELECT count(DISTINCT c.iso_numeric) AS afrika_laender_in_countries FROM countries c WHERE c.region = 'Africa';

\echo '== 3. Produkte: HS4-Umfang, Gold (7108), seltene Erden (2805, 2846), Fokusländer'
SELECT count(DISTINCT hs4_code) hs4_codes, min(year) von, max(year) bis FROM trade.trade_products;
SELECT hs4_code, count(*) zeilen, count(DISTINCT iso_numeric) melder, min(year) von, max(year) bis
FROM trade.trade_products WHERE hs4_code IN ('7108','2805','2846','2530','8112') GROUP BY 1 ORDER BY 1;
SELECT c.iso_code_3, count(*) zeilen FROM trade.trade_products tp JOIN countries c ON c.iso_numeric = tp.iso_numeric
WHERE tp.hs4_code = '7108' AND c.iso_code_3 IN ('PER','COL','BOL','ARG','MEX','DEU','URY') GROUP BY 1 ORDER BY 1;

\echo '== 4. Regionen in countries (für Zentralasien, Europa, Asien, Südamerika, Afrika)'
SELECT region, subregion, count(*) laender FROM countries GROUP BY 1,2 ORDER BY 1,2;
SELECT iso_code_3, name FROM countries WHERE subregion ILIKE '%central asia%' OR iso_code_3 IN ('KAZ','UZB','TKM','KGZ','TJK','AFG','PAK') ORDER BY 1;

\echo '== 5. FAO Ernährung: Jahre je Code-Gruppe (20-Jahre-Frage)'
SELECT i.source_id, min(i.time_period) von, max(i.time_period) bis, count(DISTINCT i.time_period) jahre, count(DISTINCT i.indicator_code) codes
FROM indicators i WHERE i.indicator_code LIKE 'FAO_FOOD%' GROUP BY 1;
SELECT i.time_period, count(DISTINCT i.iso_numeric) laender FROM indicators i
WHERE i.indicator_code = 'FAO_FOOD_GRP:meat' GROUP BY 1 ORDER BY 1;

\echo '== 6. Länder je Fokusgruppe in colonial_history, ethnic_groups, coups'
SELECT 'colonial_history' t, count(*) FROM international.colonial_history ch JOIN countries c ON c.iso_code_3 = ch.colony_iso WHERE c.iso_code_3 IN ('KAZ','UZB','TKM','KGZ','TJK','URY','COL','PER','ARG','BOL','MEX')
UNION ALL SELECT 'ethnic_groups', count(*) FROM history.ethnic_groups eg JOIN countries c ON c.iso_numeric = eg.iso_numeric WHERE c.iso_code_3 IN ('KAZ','UZB','TKM','KGZ','TJK','URY','COL','PER','ARG','BOL','MEX')
UNION ALL SELECT 'coups', count(*) FROM politics.coups cp JOIN countries c ON c.iso_numeric = cp.iso_numeric WHERE c.iso_code_3 IN ('KAZ','UZB','TKM','KGZ','TJK','URY','COL','PER','ARG','BOL','MEX');
ROLLBACK;
