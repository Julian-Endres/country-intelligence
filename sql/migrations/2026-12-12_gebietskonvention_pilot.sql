-- =====================================================================
-- ENTWURF (Claude, 12.12.2026) – Historische Staaten, Schritt 3: Gebietskonvention je Quelle, Pilot mit 5 Quellen (CI-105)
-- NICHT ausgeführt. Julian prüft und führt aus.
-- Neue Spalte sources.territory_convention (NULL = noch nicht benannt), gesetzt für WB, MADDISON, UNGAIP, VDEM, KOF.
-- Löscht nichts, ändert keine Werte. Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Test-DB: Erfolgsfall und Abbruchfall (zweiter Lauf nach COMMIT bricht ab, weil die Spalte schon existiert).
-- Belege der Zuordnung: reports/laender/ENTWURF_2026-12-12_historische_staaten_konzept.md, Abschnitt 2b/2c
--   WB, MADDISON: heutiges Gebiet (Bevölkerung 1950/1989 nachgerechnet) · UNGAIP: COW-Codes = politische Einheit
--   VDEM, KOF: Fortsetzer (V-Dem DEU 1949–1990 = BRD, CZE = ČSSR; KOF DEU ab 1970 ohne Sprung 1990)
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE miss text;
BEGIN
    SELECT string_agg(c, ', ') INTO miss
    FROM unnest(ARRAY['WB','MADDISON','UNGAIP','VDEM','KOF']) AS c
    WHERE NOT EXISTS (SELECT 1 FROM sources s WHERE s.short_code = c);
    IF miss IS NOT NULL THEN RAISE EXCEPTION 'Vorher: keine Quelle in sources für: % – Abbruch', miss; END IF;
    IF EXISTS (SELECT 1 FROM information_schema.columns
               WHERE table_name = 'sources' AND column_name = 'territory_convention') THEN
        RAISE EXCEPTION 'Vorher: sources.territory_convention existiert schon – Abbruch';
    END IF;
END $$;

ALTER TABLE sources
    ADD COLUMN territory_convention varchar(20),
    ADD CONSTRAINT chk_src_territory_convention CHECK (territory_convention IN
        ('present_territory', 'political_unit', 'continuator', 'not_applicable'));

COMMENT ON COLUMN sources.territory_convention IS
    'Gebietskonvention der Quelle für Zeiten vor Staatenbrüchen (Pilot 12.12.2026, CI-105): present_territory = Werte gelten für das Gebiet des heutigen Landes (Weltbank, Maddison); political_unit = Werte gelten für den damaligen Staat, Vorgänger stehen eigen (COW, UNGAIP); continuator = ein Code läuft über den Bruch weiter und trägt vor dem Bruch den Vorgänger (V-Dem: DEU 1949–1990 = BRD); not_applicable = Daten erst ab 1990 oder ohne Bezug; NULL = noch nicht benannt.';

UPDATE sources SET territory_convention = 'present_territory' WHERE short_code IN ('WB', 'MADDISON');
UPDATE sources SET territory_convention = 'political_unit'    WHERE short_code = 'UNGAIP';
UPDATE sources SET territory_convention = 'continuator'       WHERE short_code IN ('VDEM', 'KOF');

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM sources WHERE territory_convention IS NOT NULL;
    IF n <> 5 THEN RAISE EXCEPTION 'Nachher: % Quellen mit Konvention statt 5 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 5 Quellen mit Gebietskonvention';
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell, nur lesend):
--   scripts/db_lesen.sh "SELECT short_code, territory_convention FROM sources WHERE territory_convention IS NOT NULL ORDER BY 1;"
