-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – NOBEL (CI-168) und RSF (CI-173) als known_issues für DB v1.0.
-- Auftrag Julian 02.12. 20:49: „known issue beide abarbeiten“. Noch NICHT von Julian geprüft.
-- Regel 15.11.: Ready heißt, jeder bekannte Fehler ist behoben oder als known_issue dokumentiert.
--
-- NOBEL (CI-168), Loader src/ci/loader/nobel.py, gesperrt seit 24.11. (CI-172). Geprüft 02.12. gegen
--   data/reference/nobel_laureates_all.json (API-Abzug 23.11., 1.028 Laureaten), Loader-Logik nachgebaut:
--   (1) Wirtschaftspreis nie geladen: Loader sucht „Economics“, API liefert „Economic Sciences“ (101 Preise).
--       NOBEL:eco hat keine Werte, NOBEL:total ist ohne Wirtschaft (Name sagt das seit 24.11.).
--   (2) 28 Laureaten ohne Geburtsangabe (Organisationen, v. a. Frieden) zählen nie.
--   (3) Nur 4 API-Ländernamen sind kein exakter Treffer, 3 davon per Teilstring: „Democratic Republic of
--       the Congo“ → 178 Rep. Kongo (Mukwege, Frieden 2018, falsch); „Faroe Islands (Denmark)“ und
--       „Guadeloupe, France“ → Mutterland oder Gebiet, je nach Lesereihenfolge (nicht geprüft).
--   (4) total ≠ Summe der Kategorien bei GBR 1904 und 1998 (Befund Agent 23.11., Ursache offen).
--   Kontrolle vorher prüft (1), (3) Mukwege und (4) in der DB, sonst Abbruch.
-- RSF (CI-173), Loader src/ci/loader/rsf.py (über OWID). Beschreibung und direction (higher_is_worse) sind
--   seit Lauf 2134 (übertragen 24.11.) gesetzt. Hier nur der zweite Teil des v1.0-Umfangs (Julian 24.11.):
--   Stand 2021 und alte Skala als known_issue. Werte stimmen mit der OWID-Datei überein (Stichprobe Agent).
--   Nicht geladen (OWID-Datei, geprüft 02.12.): Kosovo, Nordzypern, OECS je 9 Zeilen, Eswatini 2013 (als „Swaziland“ ohne Code).
--   Dazu sources.description (Loader-Text „2013–2025“ war falsch), gebunden an den alten Text.
--
-- Ändert: known_issues +2 (accepted), sources.description RSF (0 oder 1 Zeile). Keine Werte, keine Metadaten.
-- Folge im Check: R5.2 accepted +2 (74 → 76), sonst nichts.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; d integer; liste text;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE short_code IN ('NOBEL', 'RSF');
    IF n <> 2 THEN RAISE EXCEPTION 'Vorher: erwartet Quellen NOBEL und RSF, gefunden % – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues
     WHERE title IN ('NOBEL: Economics prize missing, organisations not counted, some countries matched by substring',
                     'RSF: series ends in 2021 and uses the old scale (lower = more press freedom)');
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: known_issue existiert schon – schon gelaufen?'; END IF;
    SELECT string_agg(k.id || ': ' || k.title, ' | ' ORDER BY k.id) INTO liste
      FROM known_issues k
     WHERE k.indicator_code LIKE 'NOBEL:%' OR k.indicator_code LIKE 'RSF:%'
        OR k.source_id IN (SELECT id FROM sources WHERE short_code IN ('NOBEL', 'RSF'));
    RAISE NOTICE 'Vorhandene NOBEL/RSF-known_issues (erwartet keine): %', coalesce(liste, 'keine');

    -- NOBEL (1): keine Wirtschaftswerte
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'NOBEL:eco';
    RAISE NOTICE 'NOBEL:eco Werte (erwartet 0): %', n;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: NOBEL:eco hat Werte – Befund (1) stimmt nicht mehr, Abbruch'; END IF;

    -- NOBEL (3): Mukwege 2018 Frieden bei 178 Rep. Kongo, nicht bei 180 DR Kongo
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'NOBEL:pea' AND time_period = '2018' AND iso_numeric = '178';
    SELECT count(*) INTO d FROM indicators WHERE indicator_code = 'NOBEL:pea' AND time_period = '2018' AND iso_numeric = '180';
    RAISE NOTICE 'NOBEL:pea 2018: Zeilen 178 Rep. Kongo = % (erwartet 1), 180 DR Kongo = % (erwartet 0)', n, d;
    IF n <> 1 OR d <> 0 THEN RAISE EXCEPTION 'Vorher: Mukwege-Befund stimmt nicht mehr – Abbruch'; END IF;

    -- NOBEL (4): total ≠ Summe der Kategorien
    WITH s AS (
        SELECT iso_numeric, time_period,
               sum(value) FILTER (WHERE indicator_code = 'NOBEL:total') AS total,
               sum(value) FILTER (WHERE indicator_code <> 'NOBEL:total') AS summe
          FROM indicators WHERE indicator_code LIKE 'NOBEL:%'
         GROUP BY iso_numeric, time_period)
    SELECT count(*), string_agg(iso_numeric || ' ' || time_period || ': ' || coalesce(total, 0) || ' vs ' || coalesce(summe, 0), ', ' ORDER BY time_period)
      INTO n, liste FROM s WHERE coalesce(total, 0) <> coalesce(summe, 0);
    RAISE NOTICE 'NOBEL total ≠ Summe (erwartet 2, GBR 1904 und 1998): % – %', n, liste;
    IF n <> 2 THEN RAISE EXCEPTION 'Vorher: erwartet 2 Abweichungen total/Summe, gefunden % – Abbruch', n; END IF;

    -- RSF: Reihe endet 2021
    SELECT count(*), max(time_period)::int INTO n, d FROM indicators WHERE indicator_code = 'RSF:press_freedom';
    RAISE NOTICE 'RSF:press_freedom: % Werte (Agent 23.11.: 1591), letztes Jahr % (erwartet 2021)', n, d;
    IF d <> 2021 THEN RAISE EXCEPTION 'Vorher: RSF endet nicht 2021 – Abbruch'; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE indicator_code = 'RSF:press_freedom' AND direction = 'higher_is_worse';
    RAISE NOTICE 'RSF direction higher_is_worse gesetzt (erwartet 1): %', n;
END $$;

INSERT INTO known_issues (scope, source_id, title, description, decision)
SELECT 'source', id,
       'NOBEL: Economics prize missing, organisations not counted, some countries matched by substring',
       'Counts are laureates by country of birth (today''s borders, field countryNow), computed by our loader from the Nobel Prize API. Known errors in the loaded values: (1) The Economic Sciences prize is not loaded (101 prizes in the API extract of 2026-11-23): the loader looked for the label "Economics". NOBEL:eco has no values and NOBEL:total excludes economics. (2) Laureates without a place of birth (28, mostly organisations awarded the Peace Prize) are not counted. (3) Country names without an exact match were assigned by substring: Denis Mukwege (Peace 2018, born in DR Congo) is counted for the Republic of the Congo; births in the Faroe Islands and Guadeloupe are counted either for the territory or for Denmark and France. (4) NOBEL:total differs from the sum of the categories for the United Kingdom in 1904 and 1998; cause unknown. Rebuild with the central country mapping after v1.0 (backlog CI-168).',
       'accepted'
  FROM sources WHERE short_code = 'NOBEL';

INSERT INTO known_issues (scope, source_id, indicator_code, title, description, decision)
SELECT 'indicator', id, 'RSF:press_freedom',
       'RSF: series ends in 2021 and uses the old scale (lower = more press freedom)',
       'Loaded via Our World in Data (press-freedom-index-rsf, file as of 2022). The series covers 2013 to 2021; later editions are not loaded. Values use the old RSF scale, where 0 means full press freedom and higher values mean less freedom (direction higher_is_worse). Since 2022 RSF publishes a new score where 100 is best, with a changed method, so values from 2022 on must not be appended to this series without conversion. Kosovo, Northern Cyprus and the Organisation of Eastern Caribbean States are in the file but not loaded, nor is Eswatini 2013 (listed as Swaziland without a country code). Loading directly from rsf.org is planned after v1.0 (backlog CI-173).',
       'accepted'
  FROM sources WHERE short_code = 'RSF';

UPDATE sources
   SET description = 'Press Freedom Index (old scale, 0 = best), 2013–2021, via Our World in Data'
 WHERE short_code = 'RSF'
   AND description = 'Press Freedom Index – 180 countries, 2013–2025';
-- Erwartet UPDATE 1. Bei UPDATE 0 stand ein anderer Text da: nicht schlimm, Ausgabe an Claude.

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues
     WHERE title IN ('NOBEL: Economics prize missing, organisations not counted, some countries matched by substring',
                     'RSF: series ends in 2021 and uses the old scale (lower = more press freedom)')
       AND decision = 'accepted';
    IF n <> 2 THEN RAISE EXCEPTION 'Nachher: erwartet 2 known_issues, gefunden %', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 2 known_issues';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT id, scope, decision, title FROM known_issues WHERE title LIKE 'NOBEL:%' OR title LIKE 'RSF:%' ORDER BY id;"
