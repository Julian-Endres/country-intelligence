-- (Claude, 29.11.2026) – CI-188 Stufe B: loader_script auf die Pfade im Paket src/ci/ setzen
-- Ausgeführt am 29.11.2026 (Julian), Log: reports/migrations/2026-11-29_ci188_loader_script_lauf.txt. Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Altwerte aus reports/2026-11-29_loader_script.txt (34 Zeilen, 5 Pfade); Zuordnung alt → neu aus docs/ENTWURF_UMBAU_REPO.md 4.1 (Datei seit 29.11.2026 nur noch in der git-Historie).
-- Weicht die Zahl je Pfad ab, bricht die Datei ab. relational_table_metadata hat keine gefüllte Zeile (9 von 9 leer).
\set ON_ERROR_STOP on
BEGIN;

CREATE TEMP TABLE pfad (alt text PRIMARY KEY, neu text NOT NULL, erwartet int NOT NULL) ON COMMIT DROP;
INSERT INTO pfad VALUES
    ('scripts/pipeline/economy/load_cpi.py',               'src/ci/loader/ti.py',                   1),
    ('scripts/pipeline/economy/load_owid_co2.py',          'src/ci/loader/owid/co2.py',             10),
    ('scripts/pipeline/environment/load_owid_energy.py',   'src/ci/loader/owid/energy.py',          12),
    ('scripts/pipeline/governance/load_fsi_gitoc_owid.py', 'src/ci/loader/owid/who_unodc_sipri.py', 10),
    ('scripts/pipeline/governance/load_rsf.py',            'src/ci/loader/rsf.py',                  1);

-- Kontrolle vorher: Zahl je Altpfad muss stimmen, andere gefüllte Werte darf es nicht geben
DO $$
DECLARE r record; n integer;
BEGIN
    FOR r IN SELECT * FROM pfad LOOP
        SELECT count(*) INTO n FROM indicator_metadata WHERE loader_script = r.alt;
        IF n <> r.erwartet THEN
            RAISE EXCEPTION '% : erwartet %, gefunden % (schon gelaufen oder Bestand geändert)', r.alt, r.erwartet, n;
        END IF;
    END LOOP;
    SELECT count(*) INTO n FROM indicator_metadata
     WHERE coalesce(loader_script, '') <> '' AND loader_script NOT IN (SELECT alt FROM pfad);
    IF n <> 0 THEN RAISE EXCEPTION 'unbekannte loader_script-Werte: %', n; END IF;
    SELECT count(*) INTO n FROM relational_table_metadata WHERE coalesce(loader_script, '') <> '';
    IF n <> 0 THEN RAISE EXCEPTION 'relational_table_metadata hat % gefüllte loader_script (erwartet 0)', n; END IF;
END $$;

UPDATE indicator_metadata m SET loader_script = p.neu
FROM pfad p WHERE m.loader_script = p.alt;

-- Kontrolle nachher: 34 Zeilen auf 5 neuen Pfaden, kein alter Pfad mehr
DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM indicator_metadata WHERE loader_script LIKE 'scripts/pipeline/%';
    IF n <> 0 THEN RAISE EXCEPTION 'noch % alte Pfade', n; END IF;
    SELECT count(*) INTO n FROM indicator_metadata WHERE loader_script IN (SELECT neu FROM pfad);
    IF n <> 34 THEN RAISE EXCEPTION 'erwartet 34 neue Pfade, gefunden %', n; END IF;
END $$;

SELECT loader_script, count(*) FROM indicator_metadata GROUP BY 1 ORDER BY 1 NULLS LAST;

-- Nur zur Info (ändert nichts): alte Pfade im Freitext reference
SELECT indicator_code, reference FROM indicator_metadata
WHERE reference LIKE '%scripts/pipeline%' OR reference LIKE '%load\_%.py%' ORDER BY 1;

\if :{?ausfuehren}
    COMMIT;
\else
    ROLLBACK;
\endif
