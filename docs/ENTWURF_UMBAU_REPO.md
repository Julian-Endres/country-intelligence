# Repo-Umbau: Zielbild und vollständige Liste (CI-188)

**Stand:** 29.11.2026 · **ENTWURF**; Entscheidungen E1–E7 getroffen, Stufe A ausgeführt (Abschnitt 7). Erarbeitet in der Session 29.11. (Inventur, Backlog CI-14, CI-69, CI-71, CI-110, CI-135, CI-192).

> **Kurzfassung**
> - **Zielbild:** Code als Paket unter `src/ci/` mit einem **gemeinsamen Modul** (DB-Verbindung, Rohdaten-Pfade, Länder), Loader **flach nach Quelle** (Entscheidung 14.11., CI-135), Erzeugtes getrennt in `runs/`, `reports/`, `logs/`, Backups außerhalb des Repos.
> - **Liste:** 139 Code-Dateien, jede genau einmal geprüft: 96 verschieben, 8 zusammenführen, 24 entfernen, 6 klären, 5 behalten. Dazu SQL (82 Dateien), Ausgaben, Daten, Doku und eine DB-Migration.
> - **Fünf Stufen A–E**, jede für sich abnehmbar. A (Ausgaben, Löschliste) ist ohne Risiko für den Code, B (Paket) und C (Länder-Modul) sind die eigentliche Arbeit.
> - **Stand 29.11. (Abend): Stufe A ist ausgeführt**, bis auf `sql/02_seed/` und `sql/04_categories/` (siehe Abschnitt 7). Nächster Schritt: Julian prüft das Ergebnis (Abschnitt 7), dann Stufe B.

## 1. Zielbild

Ordnernamen oben **englisch**, weil der Rest des Repos und die Werkzeuge (pytest erwartet `tests/`) es sind. Im Paket bleiben die deutschen Namen, weil der Code deutsch ist (`Zuordnung`, `LaenderFehler`).

```
country-intelligence/
├── README.md              Ordnerkarte: was liegt wo, wer schreibt es
├── CLAUDE.md · PROJECT_CONTEXT.md · pyproject.toml (ersetzt requirements.txt)
│
├── src/ci/                CODE als Paket (pip install -e . im venv)
│   ├── gemeinsam/         CI-110: was alle Loader brauchen
│   │   ├── db.py          EINE Verbindung, lesend oder schreibend (heute baut jede der 75 Dateien in scripts/pipeline ihre eigene)
│   │   ├── pfade.py       Rohdaten-Pfad über das Kürzel (CI-135)
│   │   ├── quellen.csv    Zuordnungsdatei: Kürzel → Ordner, Version, Themen, Loader
│   │   └── laender/       Länder-Modul (Abschnitt 2)
│   ├── loader/            flach nach Quelle: acled.py, atop.py … Ordner nur bei mehreren
│   │                      Skripten einer Quelle (owid/, samayo/, ucdp/, wb/, who/)
│   ├── agent/             Sekretär
│   └── api/
├── tests/                 alle Tests
├── sql/
│   ├── schema.sql         aktueller Abzug (pg_dump --schema-only), ersetzt 01_setup (CI-69)
│   ├── migrations/        heute 05_migrations
│   ├── checks/            wiederkehrende Prüfungen
│   └── queries/           datierte Einmal-Prüfungen (Belege)
├── scripts/               nur Betrieb: backup_drive.sh, db_lesen.sh, launchd/, check_sources.py, gen_sources_available.py
├── docs/
│
├── data/                  NICHT im Repo
│   ├── raw/<kürzel>/<version>/     CI-135
│   ├── raw/_ungenutzt/
│   ├── raw/INDEX.md       aus quellen.csv erzeugt
│   ├── reference/<kürzel>/         Belege für den Sekretär (heute data/raw/reference)
│   ├── nach_thema/        Ansicht aus Verknüpfungen, per Skript erzeugt
│   └── state/             Lade-Zustand (heute .comtrade_state_v2.json im Hauptordner)
├── runs/                  ein Ordner je Agenten-Lauf (heute scripts/agent/output)
├── reports/               Belege: Kennzahlen, Kontrollen, migrations/, readiness/
├── logs/                  nur Laufprotokolle (.log)
└── kontext/               Archiv und Privates; kontext/sitzungen/ für die Sitzungsdateien, die die Chat-Dokus ersetzen (CI-188)

Außerhalb: ~/Projekte/country-intelligence-backups/ (heute backups/, 5,2 GB)
```

**Regel für Ausgaben:** Einzeldateien heißen `JJJJ-MM-TT_thema.ext`. Unterordner gibt es nur für Ausgaben aus mehreren Dateien. In jedem Ausgabe-Ordner liegt eine `README.md` mit drei Zeilen: was hier liegt, wer es schreibt, wie lange es bleibt. Entwürfe von Claude liegen sofort am Zielort (`ENTWURF_…`), einen Übergabeordner gibt es nicht mehr.

## 2. Länder-Modul: ein Ort für das ganze Thema

```
src/ci/gemeinsam/laender/
├── README.md        DIE Regeln. P9 in PIPELINE_STANDARD und CLAUDE.md verweisen nur noch hierher
├── zuordnung.py     heute scripts/pipeline/lib/laender.py (Zuordnung, norm, Abbruch, Eindeutigkeit)
├── codes.py         ISO2/ISO3/M49/COW/GW umrechnen, aus stamm/ statt aus Paketen
├── listen/          je Quelle eine Liste (heute 7: FH, FSI, GITOC, HENLEY, KOF, TI, WHR)
├── stamm/           cow.csv, gw.csv, sonderfaelle.csv (Kosovo, Somaliland …), fest im Repo mit Herkunft
├── countries.py     baut die Tabelle countries: heute load_countries + populate_cow_codes + map_gw_codes
└── pruefen.py       prüft alle Rohnamen einer Quelle gegen die Listen (heute fuzzy_laender_audit + ci172_entscheidung)
tests/laender/
```

Heute liegt das Thema an sechs Orten: `laender.py` mit den Listen (8 Loader nutzen es, dazu 2 Tests); 13 gesperrte Loader mit pycountry, `country_converter`, `countrycode` und Fuzzy-Suche; eigene Wege in `load_ghi.py` (`OVERRIDES_ISO3`, kopierte `norm()`), `load_fsi_gitoc_owid.py` (`NAME_OVERRIDES`), `load_glottolog.py` (pycountry), `load_polity5.py` und `load_hofstede.py` (je eine eigene `VERWERFEN`-Liste im Code); die Stammdaten an drei Orten, davon zwei Skripte mit `ALTER TABLE` zur Laufzeit; die Prüfwerkzeuge in `scripts/analysis/`; die Regeln an drei Stellen.

**Abgrenzung:** Das Modul wird in Stufe C fertig. Das Umstellen der 13 gesperrten Loader bleibt CI-172 bzw. CI-177, je Loader mit Trockenlauf neu gegen alt.

## 3. Stufen

| Stufe | Inhalt | Risiko | Abnahme |
|---|---|---|---|
| **A: Ausgaben und Löschliste** | `runs/`, `reports/`, `logs/` trennen; `Claude outputs/` auflösen; READMEs und Ordnerkarte; alles mit Aktion „entfernen“; `sql/02_seed`, `04_categories`, Mai-Sammlungen; Pfade in `runs.py`, `tools.py`, `gen_sources_available.py`, `fuzzy_laender_audit.py`, `who_dims_check.py` | gering | Dateien zählen vorher und nachher; `status.py` findet die Läufe; Tests 35/35 |
| **B: Paket** | `pyproject.toml`, `src/ci/`, `tests/`, `gemeinsam/db.py`; Loader flach nach Quelle; **28 Dateien ohne `if __name__ == "__main__"` bekommen eine `main()`** (sie verbinden sich heute schon beim Import mit der DB und laden los); 14 × `sys.path.insert` und alle `from lib…` umstellen; Pfad-Texte in `agent/batch.py` und `helpers/who_dims_check.py`; Migration für `loader_script`; `SOURCES_AVAILABLE.md` neu erzeugen | mittel: ein Import kann still brechen | `pytest`; `python -m py_compile` für jede Datei; Import erst, wenn der `main()`-Schutz drin ist (vorher prüfen per `grep __name__`), **nie ein Import-Test ohne diesen Schutz**; je ein Trockenlauf mehrerer Loader-Typen; API startet und beantwortet eine Route |
| **C: Länder-Modul** | Abschnitt 2; `load_ghi.py`, `load_polity5.py`, `load_hofstede.py` auf das Modul; P9 neu | mittel | Tests; Trockenlauf neu gegen alt für die umgestellten Loader; Kontrollländer BOL, DEU, USA, JPN, NGA |
| **D: Rohdaten (CI-135)** | `pfade.py` und `quellen.csv`; EIN Umzug mit Liste alt → neu und Prüfsummen (Basis `raw_sha256.txt` vom 14.11.); `Manuell_27-05/` und Dubletten auflösen; danach neues Backup | mittel, 7 GB | Prüfsummen vorher = nachher; jeder Loader findet seine Datei (am 14.11. fehlten 31 von 45 Pfaden; vor dem Umzug neu zählen) |
| **E: Betrieb und Schema** | `backups/` aus dem Repo; Pfade in `backup_drive.sh`, `apply.py`; launchd neu laden und mit `launchctl start` testen; `schema.sql` per `pg_dump --schema-only` (Julian), `create_ucdp_tables.py` und `01_setup` gehen darin auf | gering | Backup-Lauf schreibt an den neuen Ort; `schema.sql` baut eine leere Test-DB auf |

Reihenfolge A → B → C → D → E. D braucht `pfade.py` aus B (Vorgabe CI-135: erst die Pfad-Funktion, dann der Umzug).

## 4. Liste

Aktion **entfernen** heißt: aus dem Repo löschen, die alte Fassung bleibt in der git-Historie (Entscheidung E1). Gelöscht wird erst nach Julians Haken in dieser Liste.

### 4.1 Loader (`scripts/pipeline/`, 77 Dateien)

Die 7 Länderlisten `scripts/pipeline/lib/laender/*.csv` ziehen mit nach `src/ci/gemeinsam/laender/listen/` (Stufe C).

| ☐ | Heute | Ziel | Aktion | Stufe | Grund / Bezug |
|---|---|---|---|---|---|
| ☐ | `scripts/pipeline/governance/load_acled.py` | `src/ci/loader/acled.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/international/load_atop.py` | `src/ci/loader/atop.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/social/load_caf_wgi.py` | `src/ci/loader/caf_wgi.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/history/load_ccp.py` | `src/ci/loader/ccp.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/history/load_coldat.py` | `src/ci/loader/coldat.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/economy/load_comtrade_v2.py` | `src/ci/loader/comtrade.py` | verschieben | B | v2 wird der einzige Comtrade-Loader |
| ☐ | `scripts/pipeline/economy/load_comtrade.py` | – | **entfernen** | A | v1; v2 nennt sich selbst Ersatz |
| ☐ | `scripts/pipeline/history/load_coups.py` | `src/ci/loader/coups.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/history/load_cow.py` | `src/ci/loader/cow.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/international/load_dasid.py` | `src/ci/loader/dasid.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/international/load_ddr.py` | `src/ci/loader/ddr.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/social/load_edelman.py` | `src/ci/loader/edelman.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/history/load_epr.py` | `src/ci/loader/epr.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/health/load_fao_food.py` | `src/ci/loader/fao_food.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/health/load_fao_food_groups.py` | `src/ci/loader/fao_food_grp.py` | verschieben | B | Kürzel FAO_FOOD_GRP |
| ☐ | `scripts/pipeline/environment/load_fao_landuse.py` | `src/ci/loader/fao_land.py` | verschieben | B | Kürzel FAO_LAND |
| ☐ | `scripts/pipeline/governance/load_freedom_house.py` | `src/ci/loader/fh.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/load_fsi.py` | `src/ci/loader/fsi.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/environment/load_gbif.py` | – | **entfernen** | A | Entscheidung 29.11. (CI-192) |
| ☐ | `scripts/pipeline/environment/load_gbif_historical.py` | – | **entfernen** | A | Entscheidung 29.11. (CI-192) |
| ☐ | `scripts/pipeline/environment/load_gbif_iucn.py` | – | **entfernen** | A | Entscheidung 29.11. (CI-192) |
| ☐ | `scripts/pipeline/governance/load_gender_gap.py` | `src/ci/loader/wef_gggi.py` | verschieben | B | Kürzel WEF_GGGI |
| ☐ | `scripts/pipeline/health/load_ghi.py` | `src/ci/loader/ghi.py` | verschieben | B | eigene Länderliste → Länder-Modul (Stufe C) |
| ☐ | `scripts/pipeline/governance/load_gitoc.py` | `src/ci/loader/gitoc.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_glottolog.py` | `src/ci/loader/glottolog.py` | verschieben | B | pycountry; `except: continue` verschluckt Fehler |
| ☐ | `scripts/pipeline/international/load_henley.py` | `src/ci/loader/henley.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_hofstede.py` | `src/ci/loader/hofstede.py` | verschieben | B | eigene `VERWERFEN`-Liste → Länder-Modul (Stufe C) |
| ☐ | `scripts/pipeline/international/load_igo.py` | `src/ci/loader/igo.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/economy/load_ilostat.py` | `src/ci/loader/ilo.py` | verschieben | B | Kürzel ILO |
| ☐ | `scripts/pipeline/culture/load_imdb.py` | `src/ci/loader/imdb.py` | verschieben | B | nicht richtig geladen (CI-195) |
| ☐ | `scripts/pipeline/international/load_kof.py` | `src/ci/loader/kof.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/economy/load_maddison.py` | `src/ci/loader/maddison.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/load_marpor.py` | `src/ci/loader/marpor.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/environment/load_ndgain.py` | `src/ci/loader/ndgain.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_nobel.py` | `src/ci/loader/nobel.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/culture/load_olympics.py` | `src/ci/loader/olympics.py` | verschieben | B | Präfix `OLY` ≠ `short_code` `OLYMPICS` (Befund) |
| ☐ | `scripts/pipeline/environment/load_openmeteo.py` | `src/ci/loader/openmeteo.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/economy/load_owid_co2.py` | `src/ci/loader/owid/co2.py` | verschieben | B | Bezugsweg OWID (Entscheidung E5) |
| ☐ | `scripts/pipeline/environment/load_owid_energy.py` | `src/ci/loader/owid/energy.py` | verschieben | B | schreibt EI, EIA, EMBER (Entscheidung E5) |
| ☐ | `scripts/pipeline/governance/load_fsi_gitoc_owid.py` | `src/ci/loader/owid/who_unodc_sipri.py` | verschieben | B | toten FSI/GITOC-Teil streichen; Docstring-Name falsch |
| ☐ | `scripts/pipeline/culture/load_pew_religion.py` | `src/ci/loader/pew_rel.py` | verschieben | B | Kürzel PEW_REL |
| ☐ | `scripts/pipeline/governance/load_polity5.py` | `src/ci/loader/polity5.py` | verschieben | B | eigene `VERWERFEN`-Liste → Länder-Modul (Stufe C) |
| ☐ | `scripts/pipeline/economy/load_pwt.py` | `src/ci/loader/pwt.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/load_rsf.py` | `src/ci/loader/rsf.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_samayo.py` | `src/ci/loader/samayo/fakten.py` | verschieben | B | gesperrt (CI-172); Rohdaten-Fehler (CI-191) |
| ☐ | `scripts/pipeline/culture/load_national_dishes.py` | `src/ci/loader/samayo/gerichte.py` | verschieben | B | gesperrt (CI-172); Kürzel SAMAYO |
| ☐ | `scripts/pipeline/economy/load_cpi.py` | `src/ci/loader/ti.py` | verschieben | B | Präfix TI |
| ☐ | `scripts/pipeline/governance/load_ucdp.py` | `src/ci/loader/ucdp/konflikte.py` | verschieben | B | gesperrt (CI-172) |
| ☐ | `scripts/pipeline/governance/load_ucdp_ged_aggregate.py` | `src/ci/loader/ucdp/ged_aggregat.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/load_ucdp_ged_context.py` | `src/ci/loader/ucdp/ged_kontext.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/load_ucdp_onesided.py` | `src/ci/loader/ucdp/onesided.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/governance/create_ucdp_tables.py` | `sql/schema.sql` | zusammenführen | E | Tabellen gehören ins Schema, nicht in Python |
| ☐ | `scripts/pipeline/demographics/load_undp.py` | `src/ci/loader/undp.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_unesco_ich.py` | `src/ci/loader/unesco_ich.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/culture/load_unesco_whc.py` | `src/ci/loader/unesco_whc.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/demographics/load_unhcr.py` | `src/ci/loader/unhcr.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/international/load_un_voting.py` | `src/ci/loader/unvote.py` | verschieben | B | bleibt (E3); Trockenlauf neu gegen alt |
| ☑ | `scripts/pipeline/international/load_un_voting_1_core.py` | – | **entfernen** | B | Doppelung (E3); entfernt 29.11., Trockenlauf bestanden |
| ☑ | `scripts/pipeline/international/load_un_voting_2_alignment.py` | – | **entfernen** | B | Doppelung (E3); entfernt 29.11., Trockenlauf bestanden |
| ☑ | `scripts/pipeline/international/load_un_voting_3_minority.py` | – | **entfernen** | B | Doppelung (E3); entfernt 29.11., Trockenlauf bestanden |
| ☑ | `scripts/pipeline/international/load_un_voting_4_themes.py` | – | **entfernen** | B | Doppelung (E3); entfernt 29.11., Trockenlauf bestanden |
| ☐ | `scripts/pipeline/governance/load_vdem.py` | `src/ci/loader/vdem.py` | verschieben | B | fester Linux-Pfad (CI-100) |
| ☐ | `scripts/pipeline/culture/load_whr.py` | `src/ci/loader/whr.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/health/load_who.py` | `src/ci/loader/who/who.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/health/load_who_quickwins.py` | `src/ci/loader/who/quickwins.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/economy/load_wid.py` | `src/ci/loader/wid.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/demographics/load_wvs.py` | `src/ci/loader/wvs.py` | verschieben | B |  |
| ☐ | `scripts/pipeline/base/world_bank_historical.py` | `src/ci/loader/wb/historical.py` | verschieben | B | Zusammenführen später (CI-14, CI-106) |
| ☐ | `scripts/pipeline/load_wb_media.py` | `src/ci/loader/wb/media.py` | verschieben | B | CI-14 |
| ☐ | `scripts/pipeline/economy/load_wb_infrastructure.py` | `src/ci/loader/wb/infrastructure.py` | verschieben | B | CI-14 |
| ☐ | `scripts/pipeline/governance/load_wb_governance.py` | `src/ci/loader/wb/governance.py` | verschieben | B | CI-14 |
| ☐ | `scripts/pipeline/economy/load_resource_rents.py` | `src/ci/loader/wb/resource_rents.py` | verschieben | B | CI-14 |
| ☐ | `scripts/pipeline/base/load_countries.py` | `src/ci/gemeinsam/laender/countries.py` | zusammenführen | C | Länder-Stammdaten (Stufe C) |
| ☐ | `scripts/pipeline/governance/map_gw_codes.py` | `src/ci/gemeinsam/laender/countries.py` | zusammenführen | C | GW-Codes; ALTER TABLE zur Laufzeit |
| ☐ | `scripts/pipeline/lib/laender.py` | `src/ci/gemeinsam/laender/zuordnung.py` | verschieben | C | Kern des Länder-Moduls |
| ☐ | `scripts/pipeline/lib/test_laender.py` | `tests/laender/test_zuordnung.py` | verschieben | C |  |
| ☐ | `scripts/pipeline/health/test_load_who.py` | `tests/loader/test_who.py` | verschieben | B |  |

### 4.2 Archiv, Experimente, Analyse, Katalog (23 Dateien)

| ☐ | Heute | Ziel | Aktion | Stufe | Grund / Bezug |
|---|---|---|---|---|---|
| ☐ | `scripts/archive/wb_legacy/fix_failed_indicators.py` | `src/ci/loader/wb/legacy/` | verschieben | B | „Full-Rebuild braucht beide“ (CI-14) |
| ☐ | `scripts/archive/wb_legacy/load_demographics.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/archive/wb_legacy/load_economy.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/archive/wb_legacy/load_environment.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/archive/wb_legacy/load_governance.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/archive/wb_legacy/load_health.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/archive/wb_legacy/load_wb_wrapup.py` | `src/ci/loader/wb/legacy/` | verschieben | B | CI-14 |
| ☐ | `scripts/experimental/species_gbif_wip.py` | – | **entfernen** | A | GBIF (CI-192) |
| ☐ | `scripts/experimental/vdem_partysystem_wip.py` | – | **entfernen** | A | unfertig seit Juli |
| ☐ | `scripts/analysis/owid_explore.py` | – | **entfernen** | A | 11 Zeilen Erkundung, Mai |
| ☐ | `scripts/analysis/vdem_explore.py` | – | **entfernen** | A | Erkundung, Mai |
| ☐ | `scripts/analysis/vdem_column_exploration.py` | – | **entfernen** | A | Erkundung, Juli |
| ☐ | `scripts/analysis/project_status.py` | – | **entfernen** | A | Mai; Kennzahlen kommen heute aus sql/checks |
| ☐ | `scripts/analysis/fuzzy_laender_audit.py` | `src/ci/gemeinsam/laender/pruefen.py` | zusammenführen | C | Länder-Prüfwerkzeug |
| ☐ | `scripts/analysis/ci172_entscheidung.py` | `src/ci/gemeinsam/laender/pruefen.py` | zusammenführen | C | Länder-Prüfwerkzeug |
| ☐ | `scripts/catalog/app.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/batch_coverage.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/check_coverage.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/search.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/wb_catalog.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/who_batch_coverage.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/who_build_catalog.py` | – | **entfernen** | A | Entscheidung 29.11. |
| ☐ | `scripts/catalog/populate_cow_codes.py` | `src/ci/gemeinsam/laender/countries.py` | zusammenführen | C | COW-Codes; lädt die Liste zur Laufzeit von GitHub |

### 4.3 Agent (29 Dateien)

| ☐ | Heute | Ziel | Aktion | Stufe | Grund / Bezug |
|---|---|---|---|---|---|
| ☐ | `scripts/agent/secretary.py` | `src/ci/agent/secretary.py` | verschieben | B |  |
| ☐ | `scripts/agent/check.py` | `src/ci/agent/check.py` | verschieben | B |  |
| ☐ | `scripts/agent/review.py` | `src/ci/agent/review.py` | verschieben | B |  |
| ☐ | `scripts/agent/apply.py` | `src/ci/agent/apply.py` | verschieben | B | Backup-Pfad backups/agent/ anpassen (Stufe E) |
| ☐ | `scripts/agent/batch.py` | `src/ci/agent/batch.py` | verschieben | B |  |
| ☐ | `scripts/agent/status.py` | `src/ci/agent/status.py` | verschieben | B |  |
| ☐ | `scripts/agent/beschreibung.py` | `src/ci/agent/beschreibung.py` | verschieben | B | bleibt bis CI-130 |
| ☐ | `scripts/agent/ask.py` | – | **entfernen** | A | Entscheidung E2 (29.11.) |
| ☐ | `scripts/agent/README.md` | `src/ci/agent/README.md` | verschieben | B |  |
| ☐ | `scripts/agent/lib/__init__.py` | `src/ci/agent/lib/__init__.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/checks.py` | `src/ci/agent/lib/checks.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/decisions.py` | `src/ci/agent/lib/decisions.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/kasten.py` | `src/ci/agent/lib/kasten.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/runs.py` | `src/ci/agent/lib/runs.py` | verschieben | B | OUTPUT_ROOT → runs/ |
| ☐ | `scripts/agent/lib/selfcheck.py` | `src/ci/agent/lib/selfcheck.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/sqlfile.py` | `src/ci/agent/lib/sqlfile.py` | verschieben | B |  |
| ☐ | `scripts/agent/lib/tools.py` | `src/ci/agent/lib/tools.py` | verschieben | B | SEARCH_ROOTS anpassen |
| ☐ | `scripts/agent/lib/writer.py` | `src/ci/gemeinsam/db.py` | zusammenführen | B | Schreib-Verbindung zentral |
| ☐ | `scripts/agent/helpers/leitfaden_notion.py` | `src/ci/agent/helpers/leitfaden_notion.py` | verschieben | B |  |
| ☐ | `scripts/agent/helpers/wb_descriptions.py` | `src/ci/agent/helpers/wb_descriptions.py` | verschieben | B | wird noch gebraucht (CI-80) |
| ☐ | `scripts/agent/helpers/migrate_output.py` | – | **entfernen** | A | Einmal-Skript vom 09.11., erledigt |
| ☐ | `scripts/agent/helpers/wb_abgleich.py` | `src/ci/loader/wb/abgleich.py` | verschieben | B | Prüfung DB gegen WB-API (CI-144) |
| ☐ | `scripts/agent/helpers/who_dims_check.py` | `src/ci/loader/who/dims_check.py` | verschieben | B |  |
| ☐ | `scripts/agent/serie_2026-11-19_abend.sh` | – | **entfernen** | A | Einmal-Ablauf; Vorlage kommt in die Agent-README |
| ☐ | `scripts/agent/serie_2026-11-19_leitfaeden.sh` | – | **entfernen** | A | Einmal-Ablauf |
| ☐ | `scripts/agent/serie_2026-11-23.sh` | – | **entfernen** | A | Einmal-Ablauf |
| ☐ | `scripts/agent/serie_2026-11-23_nacht.sh` | – | **entfernen** | A | Einmal-Ablauf |
| ☐ | `scripts/agent/serie_2026-11-25.sh` | – | **entfernen** | A | Einmal-Ablauf |
| ☐ | `scripts/agent/serie_2026-11-26.sh` | – | **entfernen** | A | Einmal-Ablauf |

### 4.4 Betrieb (5 Dateien)

| ☐ | Heute | Ziel | Aktion | Stufe | Grund / Bezug |
|---|---|---|---|---|---|
| ☐ | `scripts/backup_drive.sh` | `scripts/backup_drive.sh` | behalten | – | Ziel backups/ → außerhalb (Stufe E) |
| ☐ | `scripts/db_lesen.sh` | `scripts/db_lesen.sh` | behalten | – |  |
| ☐ | `scripts/launchd/de.julian.ci-backup.plist` | `scripts/launchd/de.julian.ci-backup.plist` | behalten | – | Pfad logs/backup_launchd.err bleibt |
| ☐ | `scripts/check_sources.py` | `scripts/check_sources.py` | behalten | – |  |
| ☐ | `scripts/gen_sources_available.py` | `scripts/gen_sources_available.py` | behalten | – | Aufruf-Beispiel im Docstring nennt `scripts/agent/output` → `reports/` |

### 4.5 API (5 Dateien)

| ☐ | Heute | Ziel | Aktion | Stufe | Grund / Bezug |
|---|---|---|---|---|---|
| ☐ | `api/__init__.py` | `src/ci/api/__init__.py` | verschieben | B | Entscheidung 29.11.: bleibt |
| ☐ | `api/db.py` | `src/ci/gemeinsam/db.py` | zusammenführen | B | Verbindung zentral |
| ☐ | `api/main.py` | `src/ci/api/main.py` | verschieben | B | Start prüfen (Schema seit Mai geändert) |
| ☐ | `api/routes/__init__.py` | `src/ci/api/routes/__init__.py` | verschieben | B |  |
| ☐ | `api/routes/countries.py` | `src/ci/api/routes/countries.py` | verschieben | B | 569 Zeilen |

### 4.6 SQL

| ☐ | Heute | Ziel | Aktion | Stufe | Grund |
|---|---|---|---|---|---|
| ☐ | `sql/01_setup/` (5) | `sql/schema.sql` | **ersetzen** | E | beschreibt die DB vom Mai: `countries` ohne `cow_code`/`gw_code`, `indicator_metadata` vor v2/v3 (CI-69) |
| ☐ | `sql/02_seed/` (10) | – | **entfernen** | A | Einmal-Läufe vom Mai, nirgends genannt; die Metadaten wurden seither mit v2/v3 umgebaut (Vermutung: überholt, vor dem Löschen eine Datei gegen die DB stichproben) |
| ☐ | `sql/04_categories/` (6) | – | **entfernen** | A | Einmal-Läufe vom Mai, nirgends genannt |
| ☐ | `sql/03_queries/exploration_queries.sql`, `indicator_search.sql`, `data_quality_checks.sql` | – | **entfernen** | A | Sammlungen vom Mai |
| ☐ | `sql/03_queries/2026-11-15_readiness_check.sql`, `2026-11-10_quelleninventar.sql`, `2026-11-14_readme_kennzahlen.sql`, `ci172_kontrolle_danach.sql` | `sql/checks/` | verschieben | A | laufen wiederholt |
| ☐ | übrige 25 in `sql/03_queries/` | `sql/queries/` | verschieben | A | Belege; Kommentare `> logs/…` auf `reports/…` |
| ☐ | `sql/05_migrations/` (29) | `sql/migrations/` | verschieben | A | Stand der 5 `ENTWURF_…` vom 25.11. im Backlog klären |

### 4.7 Ausgaben, Daten, Hauptordner

| ☐ | Heute | Ziel | Aktion | Stufe |
|---|---|---|---|---|
| ☐ | `scripts/agent/output/`: 140 Lauf-Ordner | `runs/` | verschieben | A |
| ☐ | `scripts/agent/output/`: 5 Ordner, die keine Läufe sind (`db_audit`, `ilo`, `raw_inventur`, `wb_abgleich`, `readiness`), und 13 lose Prüfausgaben (dazu eine `.DS_Store`) | `reports/` | verschieben | A |
| ☐ | `logs/`: 11 Prüfausgaben (`.txt`, `.csv`), `migrations/` (35), `readiness/` (11) | `reports/` | verschieben | A |
| ☐ | `logs/`: 18 `.log` und `backup_launchd.err` | bleiben | behalten | – |
| ☐ | `Claude outputs/fuzzy_audit/` | `reports/migrations/ci172/fuzzy_audit/` | verschieben | A |
| ☐ | `Claude outputs/` Rest (8 Einträge, darunter die Kopie `checks.py.vor_pdf_fix…` und die byte-gleiche `ci171_kleinpunkte.sql`) | `kontext/claude_outputs_bis_2026-11-28/` | verschieben | A |
| ☐ | `backups/` (10 DB-Dumps, 3 Trade-Dumps, 7 vorher-CSVs, `agent/`, Rohdaten-Archiv) | `~/Projekte/country-intelligence-backups/` | verschieben | E |
| ☐ | `.comtrade_state_v2.json` | `data/state/comtrade_v2.json` | verschieben | B |
| ☐ | `.comtrade_state.json` (v1), `.comtrade_state_v2_test.json` | – | **entfernen** | A |
| ☐ | `data/raw/` (701 Dateien, 7,0 GB) | `data/raw/<kürzel>/…`, `data/reference/…` | verschieben | D |
| ☐ | `requirements.txt` (165 Pakete aus `pip freeze`; der Code importiert 16 davon direkt, dazu `pytest`, das fehlt; `uvicorn` für die API wird nicht importiert, aber gebraucht) | `pyproject.toml` (nur direkte Pakete) | ersetzen | B |

### 4.8 Doku und Einstellungen

| ☐ | Datei | Änderung | Stufe |
|---|---|---|---|
| ☐ | `README.md` | Ordnerkarte nach Abschnitt 1 | A, nach B nachziehen |
| ☐ | `CLAUDE.md` | Ausgabe-Regel; Pfade; Länder-Absatz verweist auf `laender/README.md` | A, B, C |
| ☐ | `docs/BEFEHLE.md` | alle Pfade (8 Zeilen nennen Ausgabe-Orte, 22 Zeilen `scripts/pipeline` oder `scripts/agent`); Aufrufe nach B als `python -m ci.…` | A, B |
| ☐ | `docs/ENTSCHEIDUNGEN.md` | Entscheidungen 29.11. (Zielbild, E1–E7) | A |
| ☐ | `docs/PIPELINE_STANDARD.md` | P9 → Verweis aufs Länder-Modul; Ordner und Verbindung | C |
| ☐ | `docs/SOURCES_AVAILABLE.md` | mit `gen_sources_available.py` neu erzeugen (Loader-Spalte) | B |
| ☐ | `PROJECT_CONTEXT.md` (7 Zeilen), Agent-README (13), `ENTSCHEIDUNGEN.md` (7), `PIPELINE_STANDARD.md` (5), `README.md` (3), `CLAUDE.md` (2), `RAW_INVENTUR` (2), `ARBEITSREGELN.md` (1) | Code-Pfade | B |
| ☐ | neu: `reports/UMZUG_2026-11.md` | Liste alt → neu für alle verschobenen Ausgaben und Läufe. Backlog-Einträge und Chat-Dokus nennen die alten Pfade (z. B. CI-135 `…/2026-11-14_raw_inventur/raw_sha256.txt`, CI-106 `…/2026-11-14_wb_abgleich/`); sie bleiben so stehen, die Liste übersetzt | A |
| ☐ | `.gitignore` | `scripts/agent/output/`, `Claude outputs/`, `backups/` raus; `runs/`, `reports/`, `data/` rein; Ausnahme Länderlisten auf neuen Pfad | A, B |
| ☐ | `.claude/settings.json` | Rechte aus CI-23 (deny für commit, push, add, `apply.py`, `review.py`, `.env`) | A |

### 4.9 Datenbank

| ☐ | Was | Wie | Stufe |
|---|---|---|---|
| ☐ | `loader_script` in `indicator_metadata` (34 gefüllte Zeilen) | Migration nach Muster (Probelauf mit ROLLBACK, COMMIT nur mit `-v ausfuehren=1`), alt → neu aus Abschnitt 4.1 | B |
| ☐ | Spaltenkommentar `loader_script` in beiden Metadaten-Tabellen | prüfen, ob er `scripts/pipeline/…` als Muster nennt | B |
| ☐ | `cow_code`, `gw_code` in `countries` | stehen in der DB, aber in keiner DDL; gehen in `schema.sql` auf | E |

## 5. Offene Entscheidungen (Julian)

| Nr. | Frage | Empfehlung Claude | Entscheidung Julian |
|---|---|---|---|
| E1 | „Entfernen“ = aus dem Repo löschen (git-Historie bleibt), kein Ordner `archive/` | ja | ja (29.11.) |
| E2 | `ask.py` behalten? | weg: Claude Code mit `db_lesen.sh` kann dasselbe, und in der Lernphase schreibt Julian das SQL (CI-184) | ja, `ask.py` entfernen (29.11.) |
| E3 | UN-Voting: welcher Satz bleibt? (CI-71) | Trockenlauf beider gegen die Test-DB, Vergleich mit den DB-Werten; der Satz mit „alle Altwerte gleich“ bleibt | ja (29.11.): nur `load_un_voting.py` bleibt (als `loader/unvote.py`), Abnahme per Trockenlauf neu gegen alt in Stufe B; bis dahin bleiben beide Sätze liegen |
| E4 | Weltbank: im Umbau nur nach `loader/wb/` verschieben, Zusammenführen in CI-14/CI-106 | ja, nicht beides auf einmal | ja (29.11.); die WB wird nach dem Umzug und vor Abschluss von v1.0 mit Claude Code neu aufgesetzt (CI-14, CI-106) |
| E5 | Loader über einen Bezugsweg (OWID schreibt EI, EIA, EMBER, WHO, UNODC, SIPRI): Ablage nach Bezugsweg (`loader/owid/`) oder nach Urheber? | nach Bezugsweg: eine Rohdatei, ein Ladeweg; das Präfix in der DB bleibt der Urheber (Regel 24.11.) | ja (29.11.) |
| E6 | Ordnernamen oben englisch, im Paket deutsch | ja | ja (29.11.) |
| E7 | Dieses Dokument als Plan im Repo; CI-188 verweist darauf, offene Arbeit bleibt im Backlog | ja; nach Stufe E wird es gelöscht, die Entscheidungen stehen dann in `ENTSCHEIDUNGEN.md` | ja (29.11.) |

## 6. Nebenbefunde (fürs Backlog, nicht Teil des Umbaus)

- `load_olympics.py`: Präfix `OLY`, aber `short_code` `OLYMPICS`. Die Regel vom 24.11. verlangt Präfix = `short_code`.
- `load_glottolog.py`: Ein unbekannter Zwei-Buchstaben-Code wird per `except: continue` still übersprungen (Grundsatz 7). Der Aufruf `pycountry.countries.get(alpha_2=iso3)` selbst ist richtig, die Variable heißt nur irreführend.
- `loader_script` ist bei 691 von 725 Indikatoren und bei allen 9 Tabellen leer (bekannt, CI-80). Nach Stufe B lässt es sich aus `quellen.csv` füllen.
- `SOURCES_CANDIDATES.md` nennt im Kopf „Stand 2016“.
- 28 von 75 Dateien in `scripts/pipeline` haben keinen `__main__`-Schutz und verbinden sich beim bloßen Import mit der DB (wird in Stufe B behoben, gehört aber auch zu CI-100).

## 7. Stufe A: was gemacht wurde und was bewusst liegen blieb (29.11.2026)

**Ausgeführt.**
- **Verschoben, mit Dateizahlen vorher = nachher** (1.269 Dateien, davon 1.247 verschoben, 22 Reste): 140 Lauf-Ordner nach `runs/`; Prüfausgaben, `migrations/` und `readiness/` aus `logs/` und den Agent-Ausgaben, dazu `fuzzy_audit/`, nach `reports/`; der Rest von `Claude outputs/` nach `kontext/claude_outputs_bis_2026-11-28/`; `sql/03_queries` nach `sql/checks` (4) und `sql/queries` (25); `sql/05_migrations` nach `sql/migrations` (29). Alt → neu: `reports/UMZUG_2026-11.md`.
- **Entfernt: 30 Dateien** (comtrade v1, 3 × GBIF, 2 × WIP, 4 Analyse-Explorer, 7 Katalog-Dateien, `ask.py`, `migrate_output.py`, 6 Serien-Skripte, 3 SQL-Sammlungen, 2 Zustandsdateien) und die leeren Ordner. `populate_cow_codes.py` blieb in `scripts/catalog/` (geht in Stufe C ins Länder-Modul). Die Vorlage der Serien-Skripte steht jetzt in `scripts/agent/README.md`.
- **Pfade angepasst:** `runs.py` (`RUNS_ROOT` statt `OUTPUT_ROOT`), `tools.py`, `secretary.py`, `batch.py`, `status.py`, `wb_abgleich.py`, `fuzzy_laender_audit.py`, `ci172_entscheidung.py`, `gen_sources_available.py`, `who_dims_check.py`, `load_who.py`, Hinweise in `batch.py`, alle SQL-Dateien (auch `\copy`-Pfade in den Migrationen), Docs, README, `.gitignore`.
- **Neu:** READMEs in `runs/`, `reports/`, `logs/`; `.claude/settings.json` mit den Verboten aus CI-23 (commit, push, add, `apply.py`, `review.py`, `.env`).
- **Abnahme:** Tests 35/35 vorher und nachher; `status.py` zeigt 140 Läufe, davon 35 offen (wie vorher); `leitfaden_hint` löst Läufe am neuen Ort auf; alle geänderten `.py` kompilieren.

**Nachtrag 29.11. (nach DB-Stichprobe, Julian): 15 weitere Dateien entfernt** (`sql/04_categories/` ganz, `sql/02_seed/` ohne `03_update_regions.sql`). Belege: `region` in der DB stimmt mit `03_update_regions.sql` überein (6 Werte, keine NULL); bei 4 von 6 Kategorie-Dateien, `04_update_sif_mapping.sql` und `05_rollback_wb_categories.sql` stehen Kategorien, die es nicht mehr gibt; die INSERT-Seeds sind Einmal-Läufe (Schluss aus ihrer Art, nicht aus den Namen belegt). `03_update_regions.sql` bleibt bis Stufe C.

**Zuerst bewusst liegen geblieben: `sql/02_seed/` (10) und `sql/04_categories/` (6).** `load_countries.py` schreibt `region = None`; `region` füllt erst `sql/02_seed/03_update_regions.sql`. Diese Datei gehört zum Ladeweg und zieht in Stufe C nach `countries.py`. Die übrigen Seed-Dateien und die Kategorie-Dateien (Stand Mai) sind vermutlich überholt, belegt ist das erst mit einer DB-Stichprobe (Julian, lesend): `SELECT region, count(*) FROM countries GROUP BY 1;` und `SELECT category, dimension, count(*) FROM indicator_metadata WHERE indicator_code LIKE 'EDELMAN:%' GROUP BY 1, 2;` (Datei sagt `Trust & Institutions` / `Institutional Trust`).

**Funde beim Umbau (strukturell gelöst oder fürs Backlog).**
- Muster „Pfad aus der Ordnertiefe“: `secretary.py` und `batch.py` bildeten den Lauf-Pfad mit `.parent.parent.parent` vom alten Ordner aus. Mit dem neuen Ort wäre der Pfad im Auftrag still falsch gewesen. Jetzt `runs.REPO_ROOT`.
- Migrationen lesen und schreiben über feste Pfade (`\copy … 'logs/migrations/…'`); auch die noch nicht gelaufene `ENTWURF_…ci163_dubletten.sql`. Pfade in allen SQL-Dateien auf die neuen Orte gesetzt, damit ein Probelauf an der Test-DB die Dateien findet. `backups/…`-Pfade bleiben bis Stufe E.
- `reports/` und `runs/` stehen in `.gitignore` (Plan). Damit liegt auch `reports/UMZUG_2026-11.md` nicht im Repo; sie steht lokal und im Backup.
- `ENTWURF_2026-11-25_ci177_pilot_fh_henley.sql` nennt im Kopf „Claude outputs/ci177/“ (Ordner gibt es nicht mehr, FH ist seit 28.11. neu gebaut). Kopfkommentar veraltet.

---
Herkunft: Repo per Shell am Mac (Dateien gelesen, `git log`, `grep` über Code, Doku und SQL; Zuordnung per Skript gegen den Dateibestand geprüft: 139 Einträge, keine Datei doppelt, keine fehlt); DB-Abfrage `logs/2026-11-29_loader_script.txt` (Julian, als `ci_agent_readonly`); Notion-Backlog CI-14, CI-23, CI-69, CI-71, CI-80, CI-100, CI-106, CI-110, CI-130, CI-134, CI-135, CI-144, CI-188, CI-192.
