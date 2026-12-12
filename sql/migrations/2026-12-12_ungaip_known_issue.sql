-- =====================================================================
-- Neu geschrieben nach dem Pilot-Ladelauf vom 12.12. (Schritt 4): BRD und DDR sind geladen (280, 278), verworfen bleiben 315, 678, 680 = 111 Land-Jahre.
-- ENTWURF (Claude, 12.12.2026) – UNGAIP: known_issue zu historischen Staaten (CI-266, Muster IGO 123)
-- Erst nach dem Pilot-Ladelauf vom 12.12. (logs/ungaip_pilot.log). Die Vorprüfung bindet
-- die Migration an diesen Stand: 11.501 Werte UNGAIP:IdealPointFP, Deutschland (276) erst ab 1990, 280 und 278 je 17 Werte.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md.
-- Fügt genau 1 Zeile in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Zahlen im Text: verworfene Land-Jahre aus dem Loader-Log (111 = 46 + 42 + 23), Jahresspannen
-- aus der Rohdatei data/raw/ungaip/2026-07-30/IdealpointestimatesFP_2026FP.csv (gezählt 12.12.).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; sid integer;
BEGIN
    SELECT id INTO sid FROM sources WHERE short_code = 'UNGAIP';
    IF sid IS NULL THEN RAISE EXCEPTION 'Vorher: keine Quelle UNGAIP in sources – Abbruch'; END IF;
    PERFORM set_config('ungaip.sid', sid::text, true);
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'UNGAIP: %';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Eintrag/Einträge „UNGAIP: …“ – Abbruch', n; END IF;
    -- Bindung an den Ladestand vom 12.12.
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'UNGAIP:IdealPointFP';
    IF n <> 11501 THEN RAISE EXCEPTION 'Vorher: % Werte UNGAIP:IdealPointFP statt 11501 – anderer Ladestand, Text prüfen. Abbruch', n; END IF;
    SELECT count(*) INTO n FROM indicators
     WHERE indicator_code = 'UNGAIP:IdealPointFP' AND iso_numeric = '276' AND time_period < '1990';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Werte für Deutschland vor 1990 – passt nicht zum Text. Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('ungaip.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, Quelle %', n, sid;
END $$;

INSERT INTO known_issues (scope, source_id, title, description, decision, decided_by) VALUES
(
    'source', current_setting('ungaip.sid')::integer,
    'UNGAIP: Czechoslovakia and the two Yemens are not loaded; Germany before 1990 is West and East Germany',
    'COW codes without a country row are dropped until they are loaded as own units (rule of 2026-11-15, path A, CI-105): '
    || 'Czechoslovakia (315, 1946–1992, 46 country-years), Yemen Arab Republic (678, 1947–1989, 42) and Yemen People''s Republic (680, 1967–1989, 23), 111 country-years in total. '
    || 'West Germany (COW 260) and East Germany (265) are loaded as own units 280 and 278 since 2026-12-12 (pilot of CI-105, 17 country-years each, 1973–1989); '
    || 'Germany (276, COW 255) has values from 1990 only. Never add or average 280 and 278 (country_successors, merged_into). '
    || 'The Czech Republic and Slovakia have values from 1993, Yemen (679) from 1990, Yemen 1947–1989 is not loaded. '
    || 'Codes that the source treats as one continuing state keep their whole series: '
    || 'Yugoslavia, Serbia and Montenegro and Serbia (345) are stored under Serbia, the Soviet Union and Russia (365) under Russia (decision of 2026-12-12, G3, to be reviewed when Russia and Serbia are converted). '
    || 'The list is src/ci/gemeinsam/laender/listen/UNGAIP.csv. — ACCEPTED until the remaining historical states are loaded (CI-105).',
    'accepted', 'julian'
);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'UNGAIP: %';
    IF n <> 1 THEN RAISE EXCEPTION 'Nachher: % Einträge „UNGAIP: …“ statt 1 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('ungaip.vorher')::integer + 1 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 1 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 1 Eintrag neu, known_issues %', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, decision, left(title, 90) AS titel FROM known_issues WHERE title LIKE 'UNGAIP: %' ORDER BY id;"
