# Search

Turns an everyday question ("Wie ist Uruguay so reich geworden") into indicators, tables and countries. It reads files only and never writes to the database. Questions and rules are in German.

The word matching stays as it is for now (decision of 22 Dec 2026 in `docs/ENTSCHEIDUNGEN.md`).

## Where things are

| What | Where |
|---|---|
| Concepts, words, roles, topics, regions (the truth) | Tables `search_*` in the database, changed only by migration |
| Frozen start data of 11 Dec 2026 | `sql/daten/2026-12-11_suche_v1/` |
| Search rules S1-S12, principles G1-G10 | `docs/SUCHE_REGELN.md` |
| Role rules R1-R12 | `docs/ROLLEN_REGELN.md` |
| Accepted exceptions to R3 and R4 | `ROLLEN_AUSNAHMEN.csv` |
| German country names | `laender_namen_de.txt` |
| Test questions | `testfragen/` |
| Current state from the database, working copy, backups, test runs | `reports/suche/pilot/` (local, not in git) |

## Run it

Shell, repo folder, venv active. Fetch the state first, and again after every migration:

```
python3 -m ci.suche.db_stand
E=reports/suche/pilot/db_stand/metadaten_export.json
python3 -m ci.suche.suche_pilot --export $E "Wie ist Uruguay so reich geworden"
```

## Test it

Expected results as of 26 Dec 2026, with the database state of 11 Dec 2026:

| Command (add `--export $E`) | Expected |
|---|---|
| `python3 -m ci.suche.suche_pilot --test` | 26 of 28 |
| `python3 -m ci.suche.teste_fragen testfragen_500_2026-12-05.csv` | 377 of 514 |
| `python3 -m ci.suche.teste_fragen testfragen_300_neutral_2026-12-06.csv` | 29 of 300, see below |
| `python3 -m ci.suche.teste_rollen testfragen_100_2026-12-05.csv` | concept right 92 of 101 |
| `python3 -m ci.suche.teste_rollen testfragen_rollen_2026-12-05.csv` | concept right 19 of 20 |
| `python3 -m ci.suche.teste_laender` | 70 of 70 |
| `python3 -m ci.suche.pruefe_rollen` | 0 hard violations, 53 warnings |

The 300 neutral questions name only the expected concept, not a code, so most count as partly right. They are split into practice and exam questions: never derive search words from the exam part.

## Change something

1. Copy the working files into a new folder `reports/suche/pilot/backup_YYYY-MM-DD_vor_<step>/`.
2. Change the working copy. Words: `woerter_ergaenzen` and `woerter_loeschen` with a list. Countries and groups: `laender_alias`. Try `--trocken` first.
3. Run `pruefe_rollen` and all test sets with `CI_SUCHE_CSV=1`, which reads the working copy. Compare question by question.
4. Bring the change into the database by migration, then run `db_stand` again.

Only Julian sets `checked` on background pairs and groups.
