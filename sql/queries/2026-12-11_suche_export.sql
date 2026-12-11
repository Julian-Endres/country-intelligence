-- Suchstruktur V1 lesend als ein JSON-Dokument (11.12.2026). Wahrheit sind die Tabellen search_*.
-- Aufruf: reports/suche/pilot/db_stand.py (über scripts/db_lesen.sh), von Hand: scripts/db_lesen.sh -f <diese Datei>
-- Spaltennamen entsprechen den Dateien der Pilot-Suche. ORDER BY ctid hält die Ladereihenfolge,
-- die Suche entscheidet bei Gleichstand nach Reihenfolge.
SELECT jsonb_build_object(
 'begriffe_konzepte.csv', (SELECT jsonb_agg(jsonb_build_object('konzept_id', concept_id, 'label_de', label_de, 'label_en', label_en,
        'alltagsbeschreibung', description_de, 'oberbegriff', parent_concept_id) ORDER BY ctid) FROM search_concepts),
 'begriffe_woerter.csv', (SELECT jsonb_agg(jsonb_build_object('konzept_id', concept_id, 'wort', term, 'sprache', lang, 'art', kind) ORDER BY ctid) FROM search_terms),
 'begriffe_indikatoren.csv', (SELECT jsonb_agg(jsonb_build_object('konzept_id', s.concept_id, 'indicator_code', s.indicator_code, 'rolle', s.role, 'name', m.name,
        'wann_nehmen_leitfaden', s.when_to_use_de, 'nicht_verwechseln_leitfaden', s.not_to_confuse_de, 'messart', s.measure_type) ORDER BY s.ctid)
        FROM search_concept_indicators s JOIN indicator_metadata m USING (indicator_code)),
 'themen.csv', (SELECT jsonb_agg(jsonb_build_object('thema_id', t.topic_id, 'label_de', t.label_de, 'typ', t.kind, 'alltagsfragen', t.everyday_questions_de,
        'konzepte_in_reihenfolge', (SELECT string_agg(c.concept_id, ' | ' ORDER BY c.position) FROM search_topic_concepts c WHERE c.topic_id = t.topic_id),
        'grenze_hinweis', t.limit_note_de) ORDER BY t.ctid) FROM search_topics t),
 'themen_indikatoren.csv', (SELECT jsonb_agg(jsonb_build_object('thema_id', topic_id, 'indicator_code', indicator_code, 'rolle', role) ORDER BY ctid) FROM search_topic_indicators),
 'themen_tabellen.csv', (SELECT jsonb_agg(jsonb_build_object('thema_id', topic_id, 'tabelle', schema_name || '.' || table_name, 'rolle', role,
        'auswertung_filter', filter_note_de, 'grenze', limit_note_de) ORDER BY ctid) FROM search_topic_tables),
 'regionen_alias.csv', (SELECT jsonb_agg(jsonb_build_object('alias', r.alias, 'typ', r.kind, 'bedeutung', r.meaning,
        'iso3_liste', (SELECT string_agg(g.iso_code_3, ' ' ORDER BY g.ctid) FROM search_region_members g WHERE g.alias = r.alias),
        'anzahl_laender', (SELECT count(*) FROM search_region_members g WHERE g.alias = r.alias),
        'stand', r.as_of, 'beleg', r.source_note, 'geprueft', CASE WHEN r.checked THEN 'ja' ELSE 'nein' END) ORDER BY r.ctid) FROM search_regions r),
 'begriffe_zusammenhaenge.csv', (SELECT jsonb_agg(jsonb_build_object('konzept_id', concept_id, 'hang_konzept_id', linked_concept_id, 'art', kind,
        'begruendung', reason_de, 'herkunft', origin, 'geprueft', CASE WHEN checked THEN 'ja' ELSE 'nein' END) ORDER BY ctid) FROM search_concept_links)
) AS suche;
