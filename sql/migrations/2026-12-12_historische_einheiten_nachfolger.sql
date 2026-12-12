-- =====================================================================
-- ENTWURF (Claude, 12.12.2026) – Historische Staaten, Schritt 4b: Nachfolger-Tabelle für BRD und DDR (G4; CI-105)
-- NICHT ausgeführt. Voraussetzung: 4a ausgeführt UND `python3 -m ci.gemeinsam.laender.countries --schreiben` hat 278 und 280 angelegt.
-- Fügt genau 2 Zeilen in country_successors ein: BRD (280) setzt Deutschland (276) fort; DDR (278) ging 1990 in Deutschland auf.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §3.
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF (SELECT count(*) FROM countries WHERE iso_numeric IN ('278', '280', '276')) <> 3 THEN
        RAISE EXCEPTION 'Vorher: 276, 278 und 280 müssen in countries stehen (countries.py --schreiben zuerst) – Abbruch';
    END IF;
    IF (SELECT count(*) FROM country_successors) <> 0 THEN
        RAISE EXCEPTION 'Vorher: country_successors ist nicht leer – Abbruch';
    END IF;
END $$;

INSERT INTO country_successors (predecessor_iso, successor_iso, relation, valid_from, valid_to, note) VALUES
 ('280', '276', 'continuator', 1949, 1990, 'West Germany continues as Germany (COW 260 to 255, Gleditsch-Ward 260 throughout; QoG treats 1991+ as a new case). In analyses shown as "Germany before 1990 (West Germany)", always marked.'),
 ('278', '276', 'merged_into', 1949, 1990, 'East Germany joined the Federal Republic on 3 October 1990. Never add or average East and West Germany; no values are carried over to 276.');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM country_successors;
    IF n <> 2 THEN RAISE EXCEPTION 'Nachher: % Zeilen statt 2 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 2 Nachfolger-Zeilen';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT p.iso_numeric AS vorgaenger, p.name, s.relation, s.successor_iso FROM country_successors s JOIN countries p ON p.iso_numeric = s.predecessor_iso ORDER BY 1;"
