-- =====================================================================
-- (Claude, 11.12.2026; am 11.12. von Julian ausgeführt) – Nachtrag Suchstruktur V1: 5 Suchwörter arm/reich und 43 Einwohnerbezeichnungen.
-- Julian 11.12.: „1. Ja, 2. ja“. „Amerika“ bleibt der Doppelkontinent (keine Änderung). Zuordnung Einwohner -> ISO3 aus dem Wissen von Claude.
-- Nur INSERT, ändert und löscht nichts. Vorbedingung: Stand der Migration 2026-12-11_suche_v1_tabellen (1197 Wörter, 370 Regionen).
-- Ohne -v ausfuehren=1 ROLLBACK (Probelauf). Aufruf: docs/BEFEHLE.md §2 und §3.
-- Unabhängige Kontrolle nach dem COMMIT (lesend):
--   SELECT (SELECT count(*) FROM search_terms), (SELECT count(*) FROM search_regions), (SELECT count(*) FROM search_region_members);
--   erwartet 1202 / 413 / 1525
-- =====================================================================
\set ON_ERROR_STOP on
BEGIN;

DO $$
BEGIN
    IF (SELECT count(*) FROM search_terms) <> 1197 OR (SELECT count(*) FROM search_regions) <> 370
       OR (SELECT count(*) FROM search_region_members) <> 1482 THEN
        RAISE EXCEPTION 'Vorher: Stand weicht ab (erwartet 1197 / 370 / 1482) – schon gelaufen? Abbruch';
    END IF;
END $$;

INSERT INTO search_terms (concept_id, term, lang, kind) VALUES
    ('K_ARMUT', 'arme Länder', 'de', 'alltag'),
    ('K_ARMUT', 'ärmere Länder', 'de', 'alltag'),
    ('K_ARMUT', 'ärmsten Länder', 'de', 'alltag'),
    ('K_BIP_KOPF', 'reichere Länder', 'de', 'alltag'),
    ('K_BIP_KOPF', 'reichsten Länder', 'de', 'alltag');

INSERT INTO search_regions (alias, kind, meaning, as_of, source_note, checked) VALUES
    ('Kolumbianer', 'land', 'Einwohner (COL)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Peruaner', 'land', 'Einwohner (PER)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Argentinier', 'land', 'Einwohner (ARG)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Bolivianer', 'land', 'Einwohner (BOL)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Mexikaner', 'land', 'Einwohner (MEX)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Deutsche', 'land', 'Einwohner (DEU)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Brasilianer', 'land', 'Einwohner (BRA)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Chilenen', 'land', 'Einwohner (CHL)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Venezolaner', 'land', 'Einwohner (VEN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Kubaner', 'land', 'Einwohner (CUB)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('US-Amerikaner', 'land', 'Einwohner (USA)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Kanadier', 'land', 'Einwohner (CAN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Chinesen', 'land', 'Einwohner (CHN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Japaner', 'land', 'Einwohner (JPN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Inder', 'land', 'Einwohner (IND)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Russen', 'land', 'Einwohner (RUS)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Franzosen', 'land', 'Einwohner (FRA)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Italiener', 'land', 'Einwohner (ITA)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Spanier', 'land', 'Einwohner (ESP)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Briten', 'land', 'Einwohner (GBR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Engländer', 'land', 'Einwohner (GBR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Niederländer', 'land', 'Einwohner (NLD)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Österreicher', 'land', 'Einwohner (AUT)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Schweizer', 'land', 'Einwohner (CHE)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Norweger', 'land', 'Einwohner (NOR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Dänen', 'land', 'Einwohner (DNK)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Finnen', 'land', 'Einwohner (FIN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Griechen', 'land', 'Einwohner (GRC)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Türken', 'land', 'Einwohner (TUR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Ukrainer', 'land', 'Einwohner (UKR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Australier', 'land', 'Einwohner (AUS)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Nigerianer', 'land', 'Einwohner (NGA)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Ägypter', 'land', 'Einwohner (EGY)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Iraner', 'land', 'Einwohner (IRN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Afghanen', 'land', 'Einwohner (AFG)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Syrer', 'land', 'Einwohner (SYR)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Pakistaner', 'land', 'Einwohner (PAK)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Indonesier', 'land', 'Einwohner (IDN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Vietnamesen', 'land', 'Einwohner (VNM)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Philippiner', 'land', 'Einwohner (PHL)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Südafrikaner', 'land', 'Einwohner (ZAF)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Kenianer', 'land', 'Einwohner (KEN)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true),
    ('Äthiopier', 'land', 'Einwohner (ETH)', '11.12.2026', 'Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.', true);

INSERT INTO search_region_members (alias, iso_code_3) VALUES
    ('Kolumbianer', 'COL'),
    ('Peruaner', 'PER'),
    ('Argentinier', 'ARG'),
    ('Bolivianer', 'BOL'),
    ('Mexikaner', 'MEX'),
    ('Deutsche', 'DEU'),
    ('Brasilianer', 'BRA'),
    ('Chilenen', 'CHL'),
    ('Venezolaner', 'VEN'),
    ('Kubaner', 'CUB'),
    ('US-Amerikaner', 'USA'),
    ('Kanadier', 'CAN'),
    ('Chinesen', 'CHN'),
    ('Japaner', 'JPN'),
    ('Inder', 'IND'),
    ('Russen', 'RUS'),
    ('Franzosen', 'FRA'),
    ('Italiener', 'ITA'),
    ('Spanier', 'ESP'),
    ('Briten', 'GBR'),
    ('Engländer', 'GBR'),
    ('Niederländer', 'NLD'),
    ('Österreicher', 'AUT'),
    ('Schweizer', 'CHE'),
    ('Norweger', 'NOR'),
    ('Dänen', 'DNK'),
    ('Finnen', 'FIN'),
    ('Griechen', 'GRC'),
    ('Türken', 'TUR'),
    ('Ukrainer', 'UKR'),
    ('Australier', 'AUS'),
    ('Nigerianer', 'NGA'),
    ('Ägypter', 'EGY'),
    ('Iraner', 'IRN'),
    ('Afghanen', 'AFG'),
    ('Syrer', 'SYR'),
    ('Pakistaner', 'PAK'),
    ('Indonesier', 'IDN'),
    ('Vietnamesen', 'VNM'),
    ('Philippiner', 'PHL'),
    ('Südafrikaner', 'ZAF'),
    ('Kenianer', 'KEN'),
    ('Äthiopier', 'ETH');

DO $$
BEGIN
    IF (SELECT count(*) FROM search_terms) <> 1202 OR (SELECT count(*) FROM search_regions) <> 413
       OR (SELECT count(*) FROM search_region_members) <> 1525 THEN
        RAISE EXCEPTION 'Nachher: Zeilenzahl falsch (erwartet 1202 / 413 / 1525)';
    END IF;
END $$;

SELECT (SELECT count(*) FROM search_terms) AS terms, (SELECT count(*) FROM search_regions) AS regions,
       (SELECT count(*) FROM search_region_members) AS members;

\if :{?ausfuehren}
  COMMIT;
  \echo 'COMMIT ausgeführt'
\else
  ROLLBACK;
  \echo 'ROLLBACK (Probelauf). Mit -v ausfuehren=1 ausführen.'
\endif
