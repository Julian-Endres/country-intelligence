-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – DB 1.5, M1: DASID-Zeilen von Palau und Samoa an die richtigen Länder hängen (CI-206)
-- NICHT ausgeführt. Julian prüft und führt aus. Entscheidung Julian 13.12. (DB-1.5-Plan, Punkt 1): im Dezember umhängen.
--
-- LESEKARTE
-- Problem:  Die Quelle gibt Palästina den Code von Palau (585/PLW) und Amerikanisch-Samoa den Code von Samoa (882/WSM).
--           Der Loader hat je Paar und Jahr nur die erste Rohzeile behalten, und das ist immer Palästina bzw. Amerikanisch-Samoa.
-- Lösung:   585 → 275 und 882 → 016, in source_iso und target_iso.
-- AUSNAHME: 70 Zeilen haben links und rechts denselben Code (585/585 und 882/882, je 35 Jahre). In der Rohdatei sind das
--           die Paare Palästina → Palau und Amerikanisch-Samoa → Samoa. Dort darf nur die LINKE Seite wechseln, sonst entstünde
--           „Palästina mit sich selbst“. Alle 70 Zeilen enthalten nur Nullen.
-- Beleg:    Alle 25.480 betroffenen Zeilen am 22.12. gegen DASID.zip geprüft (srcname/tgtname, sieben Wertspalten): 25.480 gleich.
-- Kontrollzahlen: 12.775 Zeilen mit 585 → 12.775 mit 275 und 35 mit 585 · ebenso 882 → 016 · Selbstpaare 182 → 112 ·
--           Zeilen gesamt 1.165.894 bleiben · Summe event_count bleibt.
-- Ändert keine Werte, löscht nichts. Danach haben Palau und Samoa fast keine Zeilen mehr (nur je 35 als Ziel): Ihre eigenen Zeilen
--           hat der Loader nie gespeichert, sie kommen mit dem Neubau im Januar. Loader src/ci/loader/dasid.py bleibt gesperrt.
-- known_issue 86 wird neu gefasst. Neu darin: Das Jahr 2019 ist in der Quelle praktisch leer (2 Ereignisse, 2018: 26.114).
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE m1_vorher ON COMMIT DROP AS
SELECT count(*) AS zeilen, sum(event_count) AS ereignisse, sum(num_state_visits) AS besuche,
       sum(positive_score) AS positiv, sum(negative_score) AS negativ,
       count(*) FILTER (WHERE '585' IN (source_iso, target_iso)) AS n585,
       count(*) FILTER (WHERE '882' IN (source_iso, target_iso)) AS n882,
       count(*) FILTER (WHERE '275' IN (source_iso, target_iso) OR '016' IN (source_iso, target_iso)) AS n_ziel,
       count(*) FILTER (WHERE source_iso = target_iso) AS selbst,
       count(*) FILTER (WHERE source_iso = target_iso AND source_iso = '585') AS selbst585,
       count(*) FILTER (WHERE source_iso = target_iso AND source_iso = '882') AS selbst882,
       sum(event_count) FILTER (WHERE source_iso = '585' AND target_iso = '376') AS nach_israel,
       count(*) FILTER (WHERE source_iso IN ('068','276','840','392','566') OR target_iso IN ('068','276','840','392','566')) AS kontrolllaender
FROM international.diplomatic_relations;

DO $$
DECLARE v m1_vorher%ROWTYPE; n integer;
BEGIN
    SELECT * INTO v FROM m1_vorher;
    IF v.zeilen <> 1165894 THEN RAISE EXCEPTION 'Vorher: % Zeilen statt 1165894 – Abbruch', v.zeilen; END IF;
    IF v.n585 <> 12775 OR v.n882 <> 12775 THEN RAISE EXCEPTION 'Vorher: 585 %, 882 % statt je 12775 – Abbruch', v.n585, v.n882; END IF;
    IF v.n_ziel <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Zeilen mit 275 oder 016 (Migration schon gelaufen?) – Abbruch', v.n_ziel; END IF;
    IF v.selbst <> 182 OR v.selbst585 <> 35 OR v.selbst882 <> 35 THEN
        RAISE EXCEPTION 'Vorher: Selbstpaare %, davon 585 %, 882 % statt 182/35/35 – Abbruch', v.selbst, v.selbst585, v.selbst882; END IF;
    -- Die Codes müssen die gemeinten Länder sein
    SELECT count(*) INTO n FROM countries
    WHERE (iso_numeric, iso_code_3) IN (('275','PSE'), ('585','PLW'), ('016','ASM'), ('882','WSM'));
    IF n <> 4 THEN RAISE EXCEPTION 'Vorher: nur % von 4 Ländercodes wie erwartet – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE id = 86 AND source_id = 147 AND title LIKE 'CI-206 %';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: known_issue 86 ist nicht der DASID-Eintrag – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle vorher ok: % Zeilen, 585 %, 882 %, Selbstpaare %', v.zeilen, v.n585, v.n882, v.selbst;
END $$;

-- Ein UPDATE für beide Seiten zugleich. Die rechte Seite bleibt, wenn links derselbe Code steht (Ausnahme oben).
UPDATE international.diplomatic_relations
SET source_iso = CASE source_iso WHEN '585' THEN '275' WHEN '882' THEN '016' ELSE source_iso END,
    target_iso = CASE WHEN target_iso = source_iso THEN target_iso
                      WHEN target_iso = '585' THEN '275'
                      WHEN target_iso = '882' THEN '016'
                      ELSE target_iso END
WHERE source_iso IN ('585', '882') OR target_iso IN ('585', '882');

UPDATE known_issues
SET title = 'CI-206 diplomatic_relations (DASID): Palau, Samoa, Morocco and others missing, year 2019 empty',
    description =
      'Origin: source (wrong country codes) and our loader (kept only the first row per pair and year), to be repaired. CAUTION, still incomplete. The source columns iso3_src/iso3_tgt are faulty: Palestine carries the code of Palau and American Samoa the code of Samoa. '
   || 'The loader matched on them and kept only the first row per source, target and year. Corrected for DB 1.5 (checked 2026-12-22): rows stored under 585 (Palau) moved to 275 (Palestine), rows stored under 882 (Samoa) moved to 016 (American Samoa), 25,480 rows, all compared with DASID.zip (srcname/tgtname), no values changed. '
   || 'Still wrong or missing: Palau (585) and Samoa (882) have only 35 rows each, as targets of Palestine and American Samoa; their own rows were never stored. '
   || '887 (Yemen): 2,555 rows are Yemen Arab Republic rows (97 differ from the rows for Yemen). 643 (Russia) and 688 (Serbia): predecessor states share the code, 35 rows each differ (self pairs). '
   || '112 self pairs remain: 77 from code collisions, 35 (Republic of the Congo, all zero) already in the source. '
   || 'Missing: Morocco (month names as ISO3 code, only 2 rows), North Korea, Taiwan, Liechtenstein, Monaco, Andorra, former East Germany, former Czechoslovakia (empty code), Kosovo. '
   || 'Year 2019 is practically empty in the source (2 events in all pairs; 2018: 28,618 in the source, 26,114 stored here): do not read the zeros of 2019 as no contact, end series in 2018. '
   || '— ACCEPTED (2026-11-30, Julian); loader src/ci/loader/dasid.py is blocked; rebuild from the source''s own codes (srcname/tgtname) in 2027.'
WHERE id = 86;

DO $$
DECLARE v m1_vorher%ROWTYPE; r record;
BEGIN
    SELECT * INTO v FROM m1_vorher;
    SELECT count(*) AS zeilen, sum(event_count) AS ereignisse, sum(num_state_visits) AS besuche,
           sum(positive_score) AS positiv, sum(negative_score) AS negativ,
           count(*) FILTER (WHERE '585' IN (source_iso, target_iso)) AS n585,
           count(*) FILTER (WHERE '882' IN (source_iso, target_iso)) AS n882,
           count(*) FILTER (WHERE '275' IN (source_iso, target_iso)) AS n275,
           count(*) FILTER (WHERE '016' IN (source_iso, target_iso)) AS n016,
           count(*) FILTER (WHERE source_iso IN ('585','882')) AS links_alt,
           count(*) FILTER (WHERE source_iso = target_iso) AS selbst,
           count(*) FILTER (WHERE source_iso = target_iso AND source_iso IN ('275','016','585','882')) AS selbst_neu,
           count(*) FILTER (WHERE (source_iso, target_iso) IN (('275','585'), ('016','882'))) AS paare,
           sum(event_count) FILTER (WHERE source_iso = '275' AND target_iso = '376') AS nach_israel,
           count(*) FILTER (WHERE source_iso IN ('068','276','840','392','566') OR target_iso IN ('068','276','840','392','566')) AS kontrolllaender
    INTO r FROM international.diplomatic_relations;
    IF r.zeilen <> v.zeilen OR r.ereignisse <> v.ereignisse OR r.besuche <> v.besuche THEN
        RAISE EXCEPTION 'Nachher: Zeilen oder Summen verändert (% / % / %) – Abbruch', r.zeilen, r.ereignisse, r.besuche; END IF;
    IF abs(r.positiv - v.positiv) > 0.001 OR abs(r.negativ - v.negativ) > 0.001 THEN RAISE EXCEPTION 'Nachher: Punktsummen verändert – Abbruch'; END IF;
    IF r.n275 <> 12775 OR r.n016 <> 12775 THEN RAISE EXCEPTION 'Nachher: 275 %, 016 % statt je 12775 – Abbruch', r.n275, r.n016; END IF;
    IF r.n585 <> 35 OR r.n882 <> 35 OR r.links_alt <> 0 OR r.paare <> 70 THEN
        RAISE EXCEPTION 'Nachher: 585 %, 882 %, links alt %, Paare % statt 35/35/0/70 – Abbruch', r.n585, r.n882, r.links_alt, r.paare; END IF;
    IF r.selbst <> 112 OR r.selbst_neu <> 0 THEN RAISE EXCEPTION 'Nachher: Selbstpaare % (davon neu %) statt 112/0 – Abbruch', r.selbst, r.selbst_neu; END IF;
    IF r.nach_israel <> v.nach_israel THEN RAISE EXCEPTION 'Nachher: Palästina → Israel % statt % – Abbruch', r.nach_israel, v.nach_israel; END IF;
    IF r.kontrolllaender <> v.kontrolllaender THEN RAISE EXCEPTION 'Nachher: Zeilen der Kontrollländer verändert – Abbruch'; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 275 %, 016 %, 585 %, 882 %, Selbstpaare %, Palästina → Israel % Ereignisse',
        r.n275, r.n016, r.n585, r.n882, r.selbst, r.nach_israel;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend). Erwartet: Israel an der Spitze der Partner Palästinas.
--   scripts/db_lesen.sh "SELECT c.name, sum(r.event_count) AS ereignisse FROM international.diplomatic_relations r JOIN countries c ON c.iso_numeric = r.target_iso WHERE r.source_iso = '275' GROUP BY c.name ORDER BY 2 DESC LIMIT 5;"
