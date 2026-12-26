"""Suchwörter aus einer Liste ergänzen (Schritt C, 05.12.2026; wiederverwendbar).

Aufruf (Shell, Repo-Ordner, venv aktiv):
    python3 -m ci.suche.woerter_ergaenzen --liste woerter_ergaenzung_C_2026-12-05.csv --backup backup_2026-12-05_vor_C --trocken
    ... ohne --trocken schreibt begriffe_woerter.csv
Liste und Backup-Ordner liegen in reports/suche/pilot/.
Liste: konzept_id, wort, sprache, art, anlass (Anlass Pflicht, G6).
Abbruch bei unbekanntem Konzept, leerem Anlass, unbekannter Art/Sprache, fehlendem Backup oder
einem Wort, das im selben Konzept schon steht. Ein Wort in einem anderen Konzept wird gemeldet (R11).
"""
import argparse, csv, sys

from ci.suche.ordner import WORK

ap = argparse.ArgumentParser()
ap.add_argument("--liste", required=True)
ap.add_argument("--backup", required=True)
ap.add_argument("--trocken", action="store_true")
a = ap.parse_args()
if not (WORK / a.backup / "begriffe_woerter.csv").exists():
    sys.exit(f"Backup fehlt: {a.backup}/begriffe_woerter.csv")
konz = {r["konzept_id"] for r in csv.DictReader(open(WORK / "begriffe_konzepte.csv", encoding="utf-8"))}
alt = list(csv.DictReader(open(WORK / "begriffe_woerter.csv", encoding="utf-8", newline="")))
felder = list(alt[0].keys())
vorhanden = {}
for r in alt:
    vorhanden.setdefault(r["wort"].lower(), set()).add(r["konzept_id"])
neu, fehler = [], []
for r in csv.DictReader(open(WORK / a.liste, encoding="utf-8", newline="")):
    k, w = r["konzept_id"], r["wort"].strip()
    if k not in konz: fehler.append(f"unbekanntes Konzept {k}")
    if not r["anlass"].strip(): fehler.append(f"Anlass fehlt: {w}")
    if r["art"] not in ("alltag", "fach", "abk"): fehler.append(f"Art {r['art']}: {w}")
    if r["sprache"] not in ("de", "en"): fehler.append(f"Sprache {r['sprache']}: {w}")
    if k in vorhanden.get(w.lower(), set()): fehler.append(f"schon da: {k} {w}")
    andere = vorhanden.get(w.lower(), set()) - {k}
    if andere: print(f"R11-Hinweis: {w} steht schon in {sorted(andere)}")
    neu.append({"konzept_id": k, "wort": w, "sprache": r["sprache"], "art": r["art"]})
    vorhanden.setdefault(w.lower(), set()).add(k)
if fehler:
    sys.exit("Abbruch:\n  " + "\n  ".join(fehler))
print(f"Wörter vorher {len(alt)}, neu {len(neu)}, nachher {len(alt) + len(neu)}")
if a.trocken:
    print("Trockenlauf, nichts geschrieben.")
    sys.exit()
with open(WORK / "begriffe_woerter.csv", "w", encoding="utf-8", newline="") as f:
    wr = csv.DictWriter(f, fieldnames=felder)
    wr.writeheader()
    wr.writerows(alt + neu)
print("geschrieben: begriffe_woerter.csv")
