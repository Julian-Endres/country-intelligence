"""Rohdaten-Umzug nach Liste (CI-135, CI-188 Stufe D). Einmal-Werkzeug, 29.11.2026.

Aufruf (Shell, Repo-Wurzel):
  python3 scripts/rohdaten_umzug.py reports/2026-11-29_rohdaten_umzug_liste.csv            Prüfen, ändert nichts
  python3 scripts/rohdaten_umzug.py reports/2026-11-29_rohdaten_umzug_liste.csv --ausfuehren  Verschieben (nur umbenennen)

Prüft vorher: jede Quelle existiert, kein Ziel existiert, kein Ziel doppelt, alles unter data/.
Bricht beim ersten Fehler ab und meldet, was schon verschoben ist. Löscht nichts.
"""
import csv, os, sys

liste = sys.argv[1]
ausfuehren = "--ausfuehren" in sys.argv
rows = [r for r in csv.DictReader(open(liste, encoding="utf-8")) if r["alt"] != r["neu"]]
fehler = []
ziele = set()
for r in rows:
    a, n = r["alt"], r["neu"]
    if not (a.startswith("data/") and n.startswith("data/")):
        fehler.append(f"nicht unter data/: {a} → {n}")
    if not os.path.isfile(a):
        fehler.append(f"Quelle fehlt: {a}")
    if os.path.exists(n):
        fehler.append(f"Ziel existiert schon: {n}")
    if n in ziele:
        fehler.append(f"Ziel doppelt: {n}")
    ziele.add(n)
if fehler:
    print(f"{len(fehler)} Fehler, nichts verschoben:\n  " + "\n  ".join(fehler[:50]))
    sys.exit(1)
print(f"Prüfung ok: {len(rows)} Dateien zu verschieben.")
if not ausfuehren:
    print("Nur geprüft. Verschieben mit --ausfuehren.")
    sys.exit(0)
fertig = 0
for r in rows:
    try:
        os.makedirs(os.path.dirname(r["neu"]), exist_ok=True)
        os.rename(r["alt"], r["neu"])
        fertig += 1
    except OSError as e:
        print(f"FEHLER bei {r['alt']} → {r['neu']}: {e}\n{fertig} von {len(rows)} schon verschoben (siehe Liste).")
        sys.exit(1)
print(f"Verschoben: {fertig} von {len(rows)}.")
