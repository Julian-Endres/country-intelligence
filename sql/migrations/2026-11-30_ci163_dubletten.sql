-- =====================================================================
-- ENTWURF (Claude, Nacht 24./25.11.2026; Ablauf 30.11. überarbeitet) – CI-163: Dubletten unter falschem Ländercode löschen
-- NICHT ausgeführt. LISTE VOR LÖSCHEN: Julian prüft beide Listen und bestätigt sie GETRENNT.
--   Prüfliste lesbar: reports/migrations/ci163/2026-11-30_pruefliste.md
--   Listen (je Zeile: id, falscher Code, Name, Jahr, Ereignis, id und Code der korrekten Zwillingszeile):
--     reports/migrations/ci163/loeschen_coups.csv                    38 Zeilen  → Schalter -v coups=1
--     reports/migrations/ci163/loeschen_constitutional_events.csv   211 Zeilen  → Schalter -v verfassung=1
--
-- Änderungen 30.11. (Inhalt und Listen unverändert gegenüber ENTWURF_2026-11-25_ci163_dubletten.sql):
--   - Muster seit 24.11.: ON_ERROR_STOP, ohne -v ausfuehren=1 ROLLBACK (Probelauf).
--   - Beide Tabellen getrennt schaltbar (-v coups=1, -v verfassung=1), damit die Löschungen getrennt
--     freigegeben und ausgeführt werden können. Ohne Schalter bricht die Datei ab.
--   - CSV-Sicherung und Sperre gegen doppelten Lauf je Tabelle, nur beim echten Lauf; erst alle Sperren prüfen,
--     dann sichern.
--   - Kontrolle nachher zählt zusätzlich, dass genau die Listenzeilen weg sind und alle Zwillinge noch da.
-- Stand DB 30.11. 15:40 (lesend, ci_agent_readonly): constitutional_events 4.335, coups 957; alle 211 bzw. 38
--   Listenzeilen und ihre Zwillinge vorhanden; die Listen decken genau alle Mehrfach-Ereignisse ab (0 außerhalb).
--
-- Ursache (Befund Claude 25.11., am 30.11. gegen Rohdaten nachgeprüft):
--   constitutional_events: load_ccp.py bildete COW-Codes mit dem Python-Paket countrycode ab; für eine Reihe
--     afrikanischer und pazifischer Staaten um einen Nachbarn verschoben. Ein späterer Lauf mit richtiger Zuordnung
--     fügte die Ereignisse ein zweites Mal ein (Schlüssel iso_numeric, year, evnt_id → kein Konflikt).
--     30.11.: Für alle 211 führt der COW-Code der Quelle über countries.cow_code auf den Code der Zeile, die bleibt,
--     nie auf den der Zeile, die gelöscht wird.
--   coups: Erster Ladelauf (id 1–838) legte Niger ↔ Nigeria vertauscht, Kongo-Brazzaville auf DR Kongo, Moldau auf
--     die Malediven. Ein zweiter Lauf (id > 1000) lud 19 Länder neu; die falschen Zeilen blieben stehen.
--     30.11.: alle 38 gegen CSPCoupsAnnualv2021 geprüft (Land, Jahr, Typ-Spalte ≥ 1, ccode → Code der Zeile, die bleibt).
--
-- Nicht Teil dieser Migration (Entscheidung Julian 25.11.):
--   (a) Historische Einheiten auf heutige Länder (P9-Verstoß): constitutional_events 185, coups 37 Zeilen → Weg A.
--       Liste: reports/migrations/ci163/historische_einheiten_constitutional_events.csv
--   (b) coups: Land-Jahr-Typ mit 2 oder mehr Ereignissen fehlen ganz (53 Kombinationen) → Neuaufbau CI-180.
--
-- Aufruf: docs/BEFEHLE.md §2 (Backup) und §3. Probelauf mit beiden Schaltern, Ausführen je Freigabe.
-- =====================================================================

\set ON_ERROR_STOP on

\if :{?coups}
\else
\set coups off
\endif
\if :{?verfassung}
\else
\set verfassung off
\endif

\if :coups
\elif :verfassung
\else
\echo 'ABBRUCH: keine Tabelle gewählt. -v coups=1 und/oder -v verfassung=1 angeben.'
\quit
\endif

\if :{?ausfuehren}
-- Sperre gegen doppelten Lauf: erst beide prüfen, dann sichern
\if :coups
\set da_co `test -e ../country-intelligence-backups/2026-11-30_ci163_vorher_coups.csv && echo 1 || echo 0`
\if :da_co
    \echo 'ABBRUCH: Sicherung coups existiert schon – die Löschung coups lief vermutlich bereits.'
    \quit
\endif
\endif
\if :verfassung
\set da_ce `test -e ../country-intelligence-backups/2026-11-30_ci163_vorher_constitutional_events.csv && echo 1 || echo 0`
\if :da_ce
    \echo 'ABBRUCH: Sicherung constitutional_events existiert schon – die Löschung lief vermutlich bereits.'
    \quit
\endif
\endif
-- Sicherungen (vor BEGIN, nur lesend)
\if :coups
\copy (SELECT * FROM politics.coups ORDER BY id) TO '../country-intelligence-backups/2026-11-30_ci163_vorher_coups.csv' CSV HEADER
\endif
\if :verfassung
\copy (SELECT * FROM politics.constitutional_events ORDER BY id) TO '../country-intelligence-backups/2026-11-30_ci163_vorher_constitutional_events.csv' CSV HEADER
\endif
\endif

BEGIN;

-- ---------------------------------------------------------------------
-- A. coups: 38 Zeilen
-- ---------------------------------------------------------------------
\if :coups
CREATE TEMP TABLE l_co (id int, iso_numeric_db text, country_name text, year int, coup_type text,
                        id_richtig int, iso_richtig text, grund text) ON COMMIT DROP;
\copy l_co FROM 'reports/migrations/ci163/loeschen_coups.csv' CSV HEADER

DO $$
DECLARE
    soll jsonb := jsonb_build_object('co_gesamt', 957, 'l_co', 38, 'co_treffer', 38, 'co_zwilling', 38);
    ist jsonb; key text;
BEGIN
    SELECT jsonb_build_object(
        'co_gesamt', (SELECT count(*) FROM politics.coups),
        'l_co', (SELECT count(*) FROM l_co),
        'co_treffer', (SELECT count(*) FROM l_co l JOIN politics.coups c
                         ON c.id = l.id AND c.iso_numeric = lpad(l.iso_numeric_db, 3, '0')
                        AND c.year = l.year AND c.coup_type = l.coup_type),
        'co_zwilling', (SELECT count(*) FROM l_co l JOIN politics.coups c
                         ON c.id = l.id_richtig AND c.iso_numeric = lpad(l.iso_richtig, 3, '0')
                        AND c.year = l.year AND c.coup_type = l.coup_type)
    ) INTO ist;
    FOR key IN SELECT jsonb_object_keys(soll) LOOP
        IF (ist ->> key)::bigint IS DISTINCT FROM (soll ->> key)::bigint THEN
            RAISE EXCEPTION 'coups Kontrolle vorher: % ist %, soll %', key, ist ->> key, soll ->> key;
        END IF;
    END LOOP;
    RAISE NOTICE 'coups Kontrolle vorher ok: %', ist;
END $$;

DELETE FROM politics.coups c USING l_co l
WHERE c.id = l.id AND c.iso_numeric = lpad(l.iso_numeric_db, 3, '0')
  AND c.year = l.year AND c.coup_type = l.coup_type;

DO $$
DECLARE n_gesamt int; n_rest int; n_zwilling int; n_dup int;
BEGIN
    SELECT count(*) INTO n_gesamt FROM politics.coups;
    SELECT count(*) INTO n_rest FROM politics.coups c JOIN l_co l ON c.id = l.id;
    SELECT count(*) INTO n_zwilling FROM politics.coups c JOIN l_co l ON c.id = l.id_richtig;
    SELECT count(*) INTO n_dup FROM (SELECT 1 FROM politics.coups GROUP BY country_name, year, coup_type
                                     HAVING count(*) > 1) x;
    IF n_gesamt <> 919 OR n_rest <> 0 OR n_zwilling <> 38 OR n_dup <> 0 THEN
        RAISE EXCEPTION 'coups Kontrolle nachher: gesamt % (soll 919), Listenzeilen übrig % (0), Zwillinge % (38), Dubletten % (0)',
            n_gesamt, n_rest, n_zwilling, n_dup;
    END IF;
    RAISE NOTICE 'coups Kontrolle nachher ok: 919 Zeilen, 38 gelöscht, 38 Zwillinge da, keine Dubletten';
END $$;
\endif

-- ---------------------------------------------------------------------
-- B. constitutional_events: 211 Zeilen
-- ---------------------------------------------------------------------
\if :verfassung
CREATE TEMP TABLE l_ce (id int, iso_numeric_db text, country_name text, year int, evnt_id int, cowcode int,
                        id_richtig int, iso_richtig text, grund text) ON COMMIT DROP;
\copy l_ce FROM 'reports/migrations/ci163/loeschen_constitutional_events.csv' CSV HEADER

DO $$
DECLARE
    soll jsonb := jsonb_build_object('ce_gesamt', 4335, 'l_ce', 211, 'ce_treffer', 211, 'ce_zwilling', 211);
    ist jsonb; key text;
BEGIN
    SELECT jsonb_build_object(
        'ce_gesamt', (SELECT count(*) FROM politics.constitutional_events),
        'l_ce', (SELECT count(*) FROM l_ce),
        'ce_treffer', (SELECT count(*) FROM l_ce l JOIN politics.constitutional_events e
                         ON e.id = l.id AND e.iso_numeric = lpad(l.iso_numeric_db, 3, '0')
                        AND e.evnt_id = l.evnt_id AND e.year = l.year),
        'ce_zwilling', (SELECT count(*) FROM l_ce l JOIN politics.constitutional_events e
                         ON e.id = l.id_richtig AND e.iso_numeric = lpad(l.iso_richtig, 3, '0')
                        AND e.evnt_id = l.evnt_id)
    ) INTO ist;
    FOR key IN SELECT jsonb_object_keys(soll) LOOP
        IF (ist ->> key)::bigint IS DISTINCT FROM (soll ->> key)::bigint THEN
            RAISE EXCEPTION 'constitutional_events Kontrolle vorher: % ist %, soll %', key, ist ->> key, soll ->> key;
        END IF;
    END LOOP;
    RAISE NOTICE 'constitutional_events Kontrolle vorher ok: %', ist;
END $$;

DELETE FROM politics.constitutional_events e USING l_ce l
WHERE e.id = l.id AND e.iso_numeric = lpad(l.iso_numeric_db, 3, '0')
  AND e.year = l.year AND e.evnt_id = l.evnt_id;

DO $$
DECLARE n_gesamt int; n_rest int; n_zwilling int; n_dup int;
BEGIN
    SELECT count(*) INTO n_gesamt FROM politics.constitutional_events;
    SELECT count(*) INTO n_rest FROM politics.constitutional_events e JOIN l_ce l ON e.id = l.id;
    SELECT count(*) INTO n_zwilling FROM politics.constitutional_events e JOIN l_ce l ON e.id = l.id_richtig;
    SELECT count(*) INTO n_dup FROM (SELECT 1 FROM politics.constitutional_events GROUP BY evnt_id
                                     HAVING count(*) > 1) x;
    IF n_gesamt <> 4124 OR n_rest <> 0 OR n_zwilling <> 211 OR n_dup <> 0 THEN
        RAISE EXCEPTION 'constitutional_events Kontrolle nachher: gesamt % (soll 4124), Listenzeilen übrig % (0), Zwillinge % (211), Dubletten % (0)',
            n_gesamt, n_rest, n_zwilling, n_dup;
    END IF;
    RAISE NOTICE 'constitutional_events Kontrolle nachher ok: 4124 Zeilen, 211 gelöscht, 211 Zwillinge da, keine Dubletten';
END $$;
\endif

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1 mit dem freigegebenen Schalter.'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT (SELECT count(*) FROM politics.coups) AS coups, (SELECT count(*) FROM politics.constitutional_events) AS ce, (SELECT count(*) FROM (SELECT evnt_id FROM politics.constitutional_events GROUP BY 1 HAVING count(*) > 1) x) AS ce_dubletten;"
--   Erwartet nach beiden Teilen: coups 919, ce 4124, ce_dubletten 0. Nur coups gelaufen: coups 919, ce 4335, ce_dubletten 211.
