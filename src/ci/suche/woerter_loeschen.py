"""Löscht Suchwörter nach einer Liste (Julian: „doppelte Wörter bereinigen“, 05.12.2026).
Aufruf (Shell, Repo-Ordner, venv aktiv): python3 -m ci.suche.woerter_loeschen --liste DATEI [--trocken] [--ziel ORDNER] [--backup ORDNER]
Liste und Backup-Ordner liegen in reports/suche/pilot/.
Jede Zeile der Liste muss genau einmal gefunden werden, sonst Abbruch. Ohne --trocken braucht es --backup
mit einem vorhandenen Ordner. --ziel schreibt in einen anderen Ordner (Simulation)."""
import csv, sys
from pathlib import Path

from ci.suche.ordner import WORK

ziel = Path(sys.argv[sys.argv.index("--ziel") + 1]) if "--ziel" in sys.argv else WORK
trocken = "--trocken" in sys.argv
if "--liste" not in sys.argv:
    sys.exit("ABBRUCH: --liste fehlt")
liste = sys.argv[sys.argv.index("--liste") + 1]
backup = sys.argv[sys.argv.index("--backup") + 1] if "--backup" in sys.argv else None
if ziel == WORK and not trocken and not (backup and (WORK / backup / "begriffe_woerter.csv").exists()):
    sys.exit("ABBRUCH: Backup fehlt")
W = list(csv.DictReader(open(WORK / "begriffe_woerter.csv", encoding="utf-8", newline="")))
L = list(csv.DictReader(open(WORK / liste, encoding="utf-8", newline="")))
raus = set()
for x in L:
    t = [i for i, w in enumerate(W) if w["konzept_id"] == x["konzept_id"] and w["wort"] == x["wort"]]
    if len(t) != 1:
        sys.exit(f"ABBRUCH: {x['konzept_id']} {x['wort']!r} {len(t)}-mal gefunden")
    raus.add(t[0])
neu = [w for i, w in enumerate(W) if i not in raus]
print(f"Wörter vorher {len(W)} · gelöscht {len(raus)} · nachher {len(neu)}")
if trocken:
    sys.exit(0)
with open(ziel / "begriffe_woerter.csv", "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["konzept_id", "wort", "sprache", "art"]); w.writeheader(); w.writerows(neu)
print("geschrieben nach", ziel)
