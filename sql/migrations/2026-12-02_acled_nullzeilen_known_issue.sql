-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – ACLED: fehlende Nullzeilen ab 2022 als known_issue (R1.6-Stichprobe). Noch NICHT von Julian freigegeben.
-- Grund (reports/readiness/2026-12-02_r16_stichprobe.md): In den ACLED-Länder-Jahr-Exporten (Stand 03.07.2026) stehen
-- Länder mit 0 bis 2021 als Zeile, ab 2022 fehlen sie meist. Rohdatei civilian fatalities: 2021 246 Länder (122 mit 0),
-- 2022 162 Länder (44 mit 0); von 85 weggefallenen Ländern hatten 79 im Jahr 2021 den Wert 0. Japan (Abdeckung seit 2018)
-- hat Zeilen nur bis 2023. In der DB haben political_violence_events, civilian_targeting_events und demonstration_events
-- ab 2022 keinen einzigen Nullwert (2021: 66 / 77 / 28). Eine fehlende Zeile heißt ab 2022 meist „0“, nicht
-- „nicht abgedeckt“. Kein Ladefehler: Der Loader übernimmt die Datei unverändert. Auffüllen mit 0 nach v1.0 (Backlog).
-- Ändert nur known_issues (1 Zeile, scope source). Keine Werte, keine Metadaten.
-- Erwartet vorher: Quelle ACLED vorhanden, known_issue mit diesem Titel noch nicht da. Weicht das ab: Abbruch.
-- Folge im Check: R5.2 accepted +1, sonst nichts.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3 (vorher Backup).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; liste text;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE short_code = 'ACLED';
    IF n <> 1 THEN RAISE EXCEPTION 'Vorher: erwartet genau 1 Quelle ACLED, gefunden % – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues WHERE title = 'ACLED: zero rows missing from 2022 on';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: known_issue existiert schon – schon gelaufen?'; END IF;
    SELECT string_agg(k.id || ': ' || k.title, ' | ' ORDER BY k.id) INTO liste
      FROM known_issues k
     WHERE k.indicator_code LIKE 'ACLED:%' OR k.source_id IN (SELECT id FROM sources WHERE short_code = 'ACLED');
    RAISE NOTICE 'Vorhandene ACLED-known_issues (zum Abgleich): %', coalesce(liste, 'keine');
    SELECT count(*) INTO n FROM indicators
     WHERE indicator_code IN ('ACLED:political_violence_events', 'ACLED:civilian_targeting_events', 'ACLED:demonstration_events')
       AND time_period ~ '^[0-9]{4}$' AND time_period::int >= 2022 AND value = 0;
    RAISE NOTICE 'Nullwerte ab 2022 in den drei Ereignis-Codes (erwartet 0): %', n;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: Befund stimmt nicht mehr (% Nullwerte ab 2022) – Abbruch', n; END IF;
END $$;

INSERT INTO known_issues (scope, source_id, title, description, decision)
SELECT 'source', id, 'ACLED: zero rows missing from 2022 on',
       'In the ACLED country-year exports (as of 2026-07-03) countries with zero events or fatalities are listed with the value 0 up to 2021, but from 2022 on most of them have no row. For political violence, civilian targeting and demonstration events there is no zero value at all from 2022 on (2021: 66, 77 and 28). A missing country-year from 2022 on therefore usually means 0, not that the country is not covered. Example: Japan is covered since 2018 but has rows only up to 2023. Country counts and medians are not comparable between 2021 and 2022. Values are loaded as delivered; filling missing years with 0 is planned after v1.0.',
       'accepted'
  FROM sources WHERE short_code = 'ACLED';

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title = 'ACLED: zero rows missing from 2022 on';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: erwartet 1 known_issue, gefunden %', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 1 known_issue';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT id, scope, decision, title FROM known_issues WHERE title LIKE 'ACLED:%' ORDER BY id;"
