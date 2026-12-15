# ENTWURF Basislinie DB 1.5 (Stand 15.12.2026)

**Status:** Entwurf, Julian prüft · **Ort:** Mac, `docs/` · Ausgangsstand, mit dem DB 1.5 gemessen wird. Alle Zahlen stammen aus den Läufen vom 15.12. (Commit `4cdc8db`, Datenbank `country_intelligence`), nichts geschätzt.

## Belege (liegen in `reports/readiness/`, nicht im Repo)
- `stand_20261215_1618.txt`: Readiness-Check v6, 0 `ERROR`
- `hist_20261215_1618.txt`: Prüfung historischer Einheiten, 0 `ERROR`, `read_only = on`
- `kontrolllaender_20261215.txt`: Werte und Quellen je Kontrollland
- Vergleichsstand: `stand_20261202_2056.txt` (v1.0)

## Grundzahlen (15.12. gegen 02.12.)
| Zahl | 02.12. | 15.12. |
|---|---|---|
| Werte in `indicators` | 5.274.806 | 5.566.772 |
| Codes in `indicator_metadata` | 725 | 757 (davon aktiv 736) |
| Quellen | 59 | 60 |

## Readiness v6: Pflichtprüfungen
Alle 17 auf Soll: R1.1–R1.5, R2.1–R2.6, R3.1, R3.2, R3.4, R4.1, R4.2, R5.1.

## Readiness v6: Info-Zahlen (Ausgangswerte; Änderung gegenüber 02.12. in Klammern)
R1.6 = 16 (+1, Fall noch nicht benannt) · R1.7 = 28 · R1.8 = 1.207 · R1.9 = 3 · R2.7 = 3 · R2.8 = 24 · R2.9 = 63 · R3.3 = 2 · R3.5 = 10 / 41 / 91 · R4.3 = 0 (−2) · R4.4 = 0 (−1) · R4.5 = 266 (+8) · R4.6 = 34 (+32) · R4.7 = 37 · R4.8 = 59 · R5.2 = 88 accepted / 0 wont_fix / 9 fixed · R5.3 = 16

## Basislinie für die neuen v7-Prüfungen
| Prüfung | Ist 15.12. | Soll v7 |
|---|---|---|
| R4.9 aktive Codes ohne `loader_script` | **399 von 736** | 0 (Pflicht) |
| R4.11 Quellen ohne `territory_convention` | 55 von 60 (gesetzt: WB, MADDISON, UNGAIP, VDEM, KOF) | Info |
| R4.10 `obs_status` | A 5.396.730 · B 903 · E 76.526 · F 366 · I 87.350 · U 6 · X 4.891 (Summe 5.566.772) | Info |
| R2.10 historische Einheiten (6 Abfragen) | 0 Befunde; nur UNGAIP trägt East Germany (278) und West Germany (280), je 68 Werte, 1973–1989 | 0 |

## Kontrollländer (Werte / Quellen)
BOL 32.402 / 46 · CHN 33.062 / 49 · DEU 34.912 / 47 · IRQ 29.185 / 47 · JPN 33.933 / 46 · MDV 26.752 / 36 · NGA 29.526 / 47 · TUV 13.978 / 24 · USA 37.102 / 46

Jede Änderung dieser Zahlen muss eine Migration oder ein Lauf erklären, sonst ist sie ein Befund.

## Wiederholen
Ablauf: `docs/BEFEHLE.md`, Abschnitt 1 (`pg_isready`, beide Läufe, `grep -c ERROR`). Die Zählungen: `scripts/db_lesen.sh` mit den Abfragen aus diesem Thread (Datum 15.12.).

## Vorschlag für `docs/ENTSCHEIDUNGEN.md` (nur wenn Julian zustimmt)
- **15.12. Basislinie DB 1.5 gilt ab dem Lauf vom 15.12.** (Julian: „basis festziehen, damit wir den status quo haben“). Ausgangsstand, gemessen am Commit `4cdc8db`: alle 17 Pflichtprüfungen von v6 auf Soll, 399 von 736 aktiven Codes ohne `loader_script`, 55 von 60 Quellen ohne `territory_convention`. Einzelzahlen: `docs/ENTWURF_2026-12-15_db15_basislinie.md`. Sicherungen: Grundchecks `docs/BEFEHLE.md` Abschnitt 1.

## Offen
- Kontrollfall der neuen v7-Prüfungen an einer Test-DB (Plan P5)
- Entscheidung, ob R4.9 mit 399 Codes Pflicht wird und wann sie abgearbeitet werden
- R1.6: welcher Code ist seit 02.12. neu aufgefallen

Herkunft: Läufe und Abfragen vom 15.12. (Julian gestartet); Plan `backlog/ENTWURF_2026-12-13_db15_plan.md` (Cloud, Entwurf).
