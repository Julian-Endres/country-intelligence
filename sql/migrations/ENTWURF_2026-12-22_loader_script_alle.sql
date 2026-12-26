-- =====================================================================
-- ENTWURF (Claude, 22.12.2026) – DB 1.5, R4.9: loader_script für alle 399 aktiven Codes nachtragen (35 Quellen)
-- NICHT ausgeführt. Julian prüft und führt aus.
-- Ersetzt sql/migrations/ENTWURF_2026-12-15_loader_script_pilot.sql (nicht zusätzlich ausführen: der Pilot trägt für fünf
-- VDEM-Codes vdem.py ein, obwohl das Skript sie bis 22.12. nicht laden konnte, siehe unten).
-- Setzt indicator_metadata.loader_script NUR dort, wo es leer ist, nie überschreiben. Ändert keine Werte, löscht nichts.
-- Beleg der Zuordnung (22.12., Code-Stand 913a69b): Jeder der 399 Codes wurde im genannten Skript gesucht. Wörtlich oder über
--   die Code-Listen des Skripts gefunden: 393. Eigenes Skript: SAMAYO:has_national_dish (samayo/gerichte.py).
--   Fünf VDEM-Codes (v2cacamps, v2psbars, v2psparban, v2psparban_ord, v2xps_party) kamen am 10.07.2026 per Hand dazu
--   (kontext/chats/CHAT_DOCUMENTATION_2026-07-10_Politics_Vollstaendigkeit.md). VORAUSSETZUNG: Der Diff an
--   src/ci/loader/vdem.py vom 22.12. (Liste ZUSATZ) ist übernommen, erst dann stimmt der Pfad für diese fünf.
-- Danach: R4.9 sinkt von 399 auf 0.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf und Backup: docs/BEFEHLE.md §2 und §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE zuordnung (sc text PRIMARY KEY, erwartet integer NOT NULL, pfad text NOT NULL) ON COMMIT DROP;
INSERT INTO zuordnung (sc, erwartet, pfad) VALUES
    ('ACLED', 5, 'src/ci/loader/acled.py'),
    ('ATOP', 6, 'src/ci/loader/atop.py'),
    ('CAF_WGI', 4, 'src/ci/loader/caf_wgi.py'),
    ('COW', 2, 'src/ci/loader/cow.py'),
    ('EDELMAN', 36, 'src/ci/loader/edelman.py'),
    ('FH', 3, 'src/ci/loader/fh.py'),
    ('FSI', 13, 'src/ci/loader/fsi.py'),
    ('GHI', 1, 'src/ci/loader/ghi.py'),
    ('GITOC', 17, 'src/ci/loader/gitoc.py'),
    ('GLOTTOLOG', 3, 'src/ci/loader/glottolog.py'),
    ('HENLEY', 4, 'src/ci/loader/henley.py'),
    ('HOFSTEDE', 6, 'src/ci/loader/hofstede.py'),
    ('IGO', 3, 'src/ci/loader/igo.py'),
    ('ILO', 9, 'src/ci/loader/ilo.py'),
    ('IMDB', 3, 'src/ci/loader/imdb.py'),
    ('KOF', 9, 'src/ci/loader/kof.py'),
    ('MADDISON', 2, 'src/ci/loader/maddison.py'),
    ('NOBEL', 6, 'src/ci/loader/nobel.py'),
    ('OPENMETEO', 3, 'src/ci/loader/openmeteo.py'),
    ('PEW_REL', 8, 'src/ci/loader/pew_rel.py'),
    ('POLITY5', 6, 'src/ci/loader/polity5.py'),
    ('PWT', 21, 'src/ci/loader/pwt.py'),
    ('SAMAYO', 4, 'src/ci/loader/samayo/fakten.py'),
    ('UCDP', 3, 'src/ci/loader/ucdp/ged_aggregat.py'),
    ('UNDP', 19, 'src/ci/loader/undp.py'),
    ('UNESCO_ICH', 3, 'src/ci/loader/unesco_ich.py'),
    ('UNESCO_WHC', 4, 'src/ci/loader/unesco_whc.py'),
    ('UNHCR', 6, 'src/ci/loader/unhcr.py'),
    ('UNVOTE', 16, 'src/ci/loader/unvote.py'),
    ('VDEM', 59, 'src/ci/loader/vdem.py'),
    ('WEF_GGGI', 5, 'src/ci/loader/wef_gggi.py'),
    ('WHO', 46, 'src/ci/loader/who/who.py'),
    ('WHR', 7, 'src/ci/loader/whr.py'),
    ('WID', 38, 'src/ci/loader/wid.py'),
    ('WVS', 19, 'src/ci/loader/wvs.py');

DO $$
DECLARE r record; n integer; gesamt integer;
BEGIN
    SELECT count(*) INTO gesamt FROM indicator_metadata WHERE status = 'active' AND coalesce(trim(loader_script), '') = '';
    IF gesamt <> 399 OR gesamt <> (SELECT sum(erwartet) FROM zuordnung) THEN
        RAISE EXCEPTION 'Vorher: % aktive Codes ohne loader_script statt 399. Abbruch', gesamt;
    END IF;
    FOR r IN SELECT * FROM zuordnung LOOP
        SELECT count(*) INTO n
        FROM indicator_metadata m JOIN sources s ON s.id = m.source_id
        WHERE s.short_code = r.sc AND m.status = 'active' AND coalesce(trim(m.loader_script), '') = '';
        IF n <> r.erwartet THEN
            RAISE EXCEPTION 'Vorher: % hat % aktive Codes ohne loader_script statt %. Abbruch', r.sc, n, r.erwartet;
        END IF;
    END LOOP;
END $$;

UPDATE indicator_metadata m
SET loader_script = CASE m.indicator_code WHEN 'SAMAYO:has_national_dish' THEN 'src/ci/loader/samayo/gerichte.py' ELSE z.pfad END
FROM sources s JOIN zuordnung z ON z.sc = s.short_code
WHERE s.id = m.source_id AND m.status = 'active' AND coalesce(trim(m.loader_script), '') = '';

DO $$
DECLARE gesamt integer; gerichte integer;
BEGIN
    SELECT count(*) INTO gesamt FROM indicator_metadata WHERE status = 'active' AND coalesce(trim(loader_script), '') = '';
    IF gesamt <> 0 THEN RAISE EXCEPTION 'Nachher: % aktive Codes ohne loader_script statt 0. Abbruch', gesamt; END IF;
    SELECT count(*) INTO gerichte FROM indicator_metadata WHERE loader_script = 'src/ci/loader/samayo/gerichte.py';
    IF gerichte <> 1 THEN RAISE EXCEPTION 'Nachher: % Codes mit samayo/gerichte.py statt 1. Abbruch', gerichte; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 399 -> 0';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend). Erwartet 51 Zeilen und keine leere Spalte loader_script:
--   scripts/db_lesen.sh "SELECT s.short_code, m.loader_script, count(*) FROM indicator_metadata m JOIN sources s ON s.id = m.source_id WHERE m.status = 'active' GROUP BY 1, 2 ORDER BY 1, 2;"
