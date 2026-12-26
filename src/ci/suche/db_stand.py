"""Holt den Stand der Suche aus der Datenbank (11.12.2026, Julian: „ja“). Wahrheit sind die Tabellen search_*.

Aufruf (Shell, Repo-Ordner, venv aktiv):  python3 -m ci.suche.db_stand
Liest nur (scripts/db_lesen.sh, ci_agent_readonly) und schreibt nach reports/suche/pilot/db_stand/:
  die acht Dateien der Suche und metadaten_export.json (Namen, Keywords, Abdeckung der Indikatoren).
Danach: python3 -m ci.suche.suche_pilot --export reports/suche/pilot/db_stand/metadaten_export.json "Frage"
Bricht ab, wenn eine Abfrage scheitert oder eine Tabelle leer ist.
"""
import csv
import json
import subprocess
import sys

from ci.gemeinsam.pfade import REPO_ROOT as REPO
from ci.suche.ordner import WORK

ZIEL = WORK / "db_stand"


def abfrage(datei):
    lauf = subprocess.run([str(REPO / "scripts" / "db_lesen.sh"), "-f", str(REPO / "sql" / "queries" / datei)],
                          capture_output=True, text=True)
    if lauf.returncode != 0:
        sys.exit(f"ABBRUCH: {datei}: {lauf.stderr.strip()}")
    zeilen = [z.strip() for z in lauf.stdout.split("\n") if z.strip().startswith("{")]
    if len(zeilen) != 1:
        sys.exit(f"ABBRUCH: {datei}: {len(zeilen)} JSON-Zeilen statt 1")
    return json.loads(zeilen[0])


suche = abfrage("2026-12-11_suche_export.sql")
meta = abfrage("2026-12-03_metadaten_export.sql")
leer = [n for n, r in suche.items() if not r]
if leer or not meta.get("indicators"):
    sys.exit(f"ABBRUCH: leer {leer or 'indicators'}")
ZIEL.mkdir(parents=True, exist_ok=True)
for name, rows in suche.items():
    with open(ZIEL / name, "w", encoding="utf-8", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        w.writeheader()
        w.writerows({k: "" if v is None else v for k, v in r.items()} for r in rows)
    print(f"{name:30s} {len(rows):5d}")
(ZIEL / "metadaten_export.json").write_text(json.dumps(meta, ensure_ascii=False), encoding="utf-8")
print(f"{'metadaten_export.json':30s} {len(meta['indicators']):5d} Indikatoren")
