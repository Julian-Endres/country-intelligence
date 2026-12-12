# Länder-Modul

**Stand:** 29.11.2026 (CI-188 Stufe C). Ein Ort für alles, was Länder betrifft. P9 in `docs/PIPELINE_STANDARD.md` und `CLAUDE.md` verweisen hierher.

## Was liegt wo

| Datei | Zweck |
|---|---|
| `zuordnung.py` | Rohwert einer Quelle (+ Jahr) → `iso_numeric`. Alle Loader nutzen nur diese Klasse. |
| `listen/<QUELLE>.csv` | Je Quelle die Entscheidungen, die vom exakten Treffer abweichen (Stand 12.12.: 16, FAOSTAT, FH, FSI, GHI, GITOC, HENLEY, HOFSTEDE, IGO, KOF, POLITY5, TI, UNGAIP, WB, WHO, WHR, WVS; Zahl mit `ls listen/*.csv | wc -l` prüfen). |
| `stamm/countries.csv` | Die Tabelle `countries` als feste Datei (249 Länder). Wahrheit für die Tabelle. |
| `countries.py` | Baut bzw. prüft die Tabelle `countries` aus `stamm/countries.csv`. |
| `werkzeuge/fuzzy_audit.py` | Prüfwerkzeug CI-172: wohin die alten Fuzzy-Wege der gesperrten Loader Namen schicken. Nur lesend. |

Tests: `tests/laender/`.

## Regeln

1. **Code vor Name.** Bringt die Quelle ISO3, ISO2, M49, COW oder GW mit, gilt der Code (`art="iso3"` usw.). Eigene Kürzel der Quelle, die nur wie Codes aussehen (Polity `scode`, Hofstede `ctr`), laufen mit `art="eigen"`: nur über die Liste, kein Rückfall auf `countries` (Hofstede `BEN` = Belgien flämisch, nicht Benin).
2. **Namen nur exakt** nach Normalisierung (Kleinschreibung, Akzente, `&` → and, Apostrophe, Leerraum) gegen `countries.name`, oder über die Liste der Quelle.
3. **Die Liste hat Vorrang**, auch vor einem exakten Treffer. Steht ein Schlüssel in der Liste, aber nicht für dieses Jahr, gibt es keinen Rückfall.
4. **Listenformat:** `schluessel, name_quelle, iso3, aktion, grund, von, bis, beleg`. `aktion` = `zuordnen` (iso3 Pflicht) oder `verwerfen` (grund Pflicht, iso3 leer). `von`/`bis` = Jahre einschließlich, leer = offen. Überlappende Zeiträume je Schlüssel sind ein Formfehler.
5. **Verwerfen nur mit Grund** (und `known_issue`, das legt die Migration an). Wir summieren und teilen nie selbst auf.
6. **Unbekannt → Abbruch** mit der vollständigen Liste aller fehlenden Rohwerte. Vorschläge (difflib) sind nur Hilfe beim Ausfüllen, nie ein Ladeweg.
7. **Eins zu eins je Jahr:** Landen zwei verschiedene Rohwerte im selben Jahr auf demselben Land, bricht `pruefe_eindeutig()` ab (Niger/Nigeria).
8. **Keine Fuzzy-Suche, keine Pakete** (pycountry, countrycode, country_converter), keine Teilstrings im Ladeweg. Der Test `test_neue_loader_ohne_unscharfe_wege` prüft das für die umgestellten Loader.

Nicht-Länder wie Kosovo und Somaliland fehlen in `countries` (#105). Bis dahin: `verwerfen` mit Grund.

## Benutzung im Loader

```python
from ci.gemeinsam.laender.zuordnung import Zuordnung, LaenderFehler

z = Zuordnung.aus_db(cur, quelle="FH", art="name")
z.pruefe_alle([(name, jahr) for ...])   # Abbruch mit Liste, falls etwas fehlt
iso = z.iso_numeric(name, jahr)         # None = laut Liste verworfen
z.pruefe_eindeutig()                    # nach dem Parsen
log.info(z.bericht_text())              # Wege und Verworfenes, namentlich
```

Liste einer Quelle gegen die DB prüfen (Shell, Repo-Wurzel, venv aktiv; liest nur): `python -m ci.gemeinsam.laender.zuordnung FH` (bei eigenen Kürzeln `--art eigen`).

## Stammdaten `countries`

`stamm/countries.csv` ist der Abzug der Tabelle `countries` vom 29.11.2026 (aus `backups/db_backup_20261129_vor_ci71.dump`). Herkunft der Spalten, Stand Mai 2026:
- `iso_numeric`, `name`, `iso_code_3`, `iso_code_2`, `subregion`, `capital`, `latitude`, `longitude`, `area_km2`, `is_landlocked`, `flag_url`: RestCountries v3.1 (`load_countries.py`, entfernt 29.11.2026). `is_island` ist überall `f` (nie befüllt).
- `region`: aus `subregion` abgeleitet (`sql/02_seed/03_update_regions.sql`, entfernt 29.11.2026); ohne `subregion` → `Antarctic`.
- `cow_code`: COW-Liste über das Kürzel `StateAbb` (`populate_cow_codes.py`, entfernt 29.11.2026).
- `gw_code`: Gleditsch-Ward über `country_converter` plus 3 Ausnahmen (`map_gw_codes.py`, entfernt 29.11.2026).
- **Gebietskonvention der Codes (12.12.):** `cow_code` und `gw_code` tragen die Kontinuitätsannahme ihres Systems. COW setzt Deutschland ab 1990 mit 255 fort, Gleditsch-Ward mit 260; Jemen COW 679, GW 678; Serbien COW 345, GW ab 2006 340. Wer über einen der Codes zuordnet, übernimmt die Annahme dieses Systems. Geprüft gegen GW-Liste v7.0: CZE `gw_code` 315 (= Tschechoslowakei) und SRB 345 (= Jugoslawien) sind falsch, richtig 316 und 340 (Korrektur offen, CI-105).

Änderungen an Ländern nur in dieser Datei, dann `python -m ci.gemeinsam.laender.countries` (Trockenlauf, zeigt alt → neu) und mit `--schreiben` übernehmen. Ein Land, das in der Datei fehlt, wird nie gelöscht, nur gemeldet.
