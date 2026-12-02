-- =====================================================================
-- ENTWURF (Claude, 02.12.2026) – IGO nach dem Neuladen (CI-186): drei known_issues
-- Erst ausführen, NACHDEM `python -m ci.loader.igo --schreiben` gelaufen ist. Die Vorprüfung bindet
-- die Migration daran: Gibt es noch keinen Wert IGO:n_observer > 0, ist der alte Stand noch da → Abbruch.
-- Ohne -v ausfuehren=1 endet die Datei mit ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Fügt genau 3 Zeilen in known_issues ein (läuft nicht doppelt). Löscht nichts, ändert keine Werte.
-- Zahlen in den Texten: nur aus Codebook und Länderliste, nicht aus der DB. Zahlen des Laufs (Land-Jahre
-- mit -9, verworfene Land-Jahre) stehen im Loader-Log; sie kommen erst nach dem Lauf in die Texte, wenn
-- Julian das will (Platzhalter gibt es keine).
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
DECLARE n integer; sid integer;
BEGIN
    SELECT id INTO sid FROM sources WHERE short_code = 'IGO';
    IF sid IS NULL THEN RAISE EXCEPTION 'Vorher: keine Quelle IGO in sources – Abbruch'; END IF;
    PERFORM set_config('igo.sid', sid::text, true);
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'IGO: %';
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: schon % Eintrag/Einträge „IGO: …“ – Abbruch', n; END IF;
    -- Bindung an den neuen Ladestand: der alte Loader schrieb n_observer immer 0
    SELECT count(*) INTO n FROM indicators WHERE indicator_code = 'IGO:n_observer' AND value > 0;
    IF n = 0 THEN RAISE EXCEPTION 'Vorher: IGO:n_observer ist überall 0 – der Loader ist noch nicht neu gelaufen. Abbruch'; END IF;
    SELECT count(*) INTO n FROM indicators i
      JOIN indicators f ON f.iso_numeric = i.iso_numeric AND f.time_period = i.time_period
                       AND f.indicator_code = 'IGO:n_full'
     WHERE i.indicator_code = 'IGO:n_memberships' AND i.value < f.value;
    IF n <> 0 THEN RAISE EXCEPTION 'Vorher: % Land-Jahre mit n_memberships < n_full – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    PERFORM set_config('igo.vorher', n::text, true);
    RAISE NOTICE 'Kontrolle vorher ok: known_issues %, Quelle %', n, sid;
END $$;

INSERT INTO known_issues (scope, source_id, title, description, decision, decided_by) VALUES
(
    'source', current_setting('igo.sid')::integer,
    'IGO: membership counts were wrong until the reload of 2026-12 (CI-186)',
    'Until the reload in December 2026 the loader counted memberships from the dyadic file (dyadic_formatv3.csv). '
    || 'That file only codes joint full memberships of two states, so associate members and observers were missing '
    || '(IGO:n_observer was always 0, IGO:n_memberships equal to IGO:n_full), and only the first state of each pair was counted, '
    || 'which undercounted or dropped states with high COW codes. Since the reload the values come from the state-year file '
    || '(state_year_formatv3.csv, codebook version 3.0b). — FIXED; the loader src/ci/loader/igo.py is corrected.',
    'fixed', 'julian'
),
(
    'source', current_setting('igo.sid')::integer,
    'IGO: historical states are not loaded; Germany has no values 1955–1989',
    'COW codes without a present-day country are dropped until they are loaded as own units (rule of 2026-11-15, path A, CI-105): '
    || 'German states before 1871, German Federal Republic (260) and German Democratic Republic (265), Austria-Hungary, Czechoslovakia, '
    || 'Italian states before 1861, Zanzibar, North and South Yemen, Korea before 1948, South Vietnam, and Kosovo. '
    || 'Germany (COW 255) has values until 1945 and from 1990. Codes that COW treats as one continuing state keep their whole series '
    || '(the source defines the unit): Yugoslavia/Serbia (345) is stored under Serbia, Russia/Soviet Union (365) under Russia. '
    || 'The list is src/ci/gemeinsam/laender/listen/IGO.csv. — ACCEPTED for DB v1.0.',
    'accepted', 'julian'
),
(
    'source', current_setting('igo.sid')::integer,
    'IGO: counts are lower bounds where membership is missing (-9); before 1965 partly imputed',
    'The source codes a membership as -9 when an organization existed but no information was found for that state and year. '
    || 'These cells are not counted, so the value is a lower bound for that country-year; a country-year where every existing '
    || 'organization is -9 has no value. Before 1965 the source partly imputed yearly membership from five-year values '
    || '(Wallace and Singer); the state-year file does not mark which cells are imputed. IGO:n_observer counts associate members (2) '
    || 'and observers (3) together. — ACCEPTED for DB v1.0.',
    'accepted', 'julian'
);

DO $$
DECLARE n integer;
BEGIN
    SELECT count(*) INTO n FROM known_issues WHERE title LIKE 'IGO: %';
    IF n <> 3 THEN RAISE EXCEPTION 'Nachher: % Einträge „IGO: …“ statt 3 – Abbruch', n; END IF;
    SELECT count(*) INTO n FROM known_issues;
    IF n <> current_setting('igo.vorher')::integer + 3 THEN RAISE EXCEPTION 'Nachher: known_issues % statt vorher + 3 – Abbruch', n; END IF;
    RAISE NOTICE 'Kontrolle nachher ok: 3 Einträge neu, known_issues %', n;
END $$;

\if :{?ausfuehren}
COMMIT;
\echo 'COMMIT ausgeführt.'
\else
ROLLBACK;
\echo 'Probelauf: ROLLBACK. Zum Ausführen: -v ausfuehren=1'
\endif

-- Unabhängige Abfrage danach (Shell):
--   psql -d country_intelligence -X -P pager=off -c "SELECT id, decision, left(title, 90) AS titel FROM known_issues WHERE title LIKE 'IGO: %' ORDER BY id;"
