"""Erzeugt data/raw/INDEX.md und die Themen-Ansicht data/nach_thema/ aus src/ci/gemeinsam/quellen.csv (CI-135).

Aufruf (Shell, Repo-Wurzel, venv aktiv):  python3 scripts/rohdaten_index.py
Schreibt nur INDEX.md und Verknüpfungen in data/nach_thema/<NN_thema>/<kürzel> → ../../raw/<kürzel>.
Bricht ab, wenn ein Ordner aus quellen.csv fehlt. Ordner in data/raw ohne Zeile in quellen.csv
listet INDEX.md unter „Ohne Zuordnung“ auf (Revision 23.12.2026: 15 Ordner waren unsichtbar). Vorhandene Verknüpfungen werden neu gesetzt,
andere Dateien in data/nach_thema/ fasst das Skript nicht an.
"""
import os
import sys
from pathlib import Path

from ci.gemeinsam.pfade import REPO_ROOT, ROHDATEN, quellen, rohordner

THEMEN = {"01": "bevoelkerung", "02": "gesundheit", "03": "bildung", "04": "wirtschaft", "05": "infrastruktur",
          "06": "umwelt", "07": "politik", "08": "kultur", "09": "geschichte", "10": "international"}

q = quellen()
fehlt = [k for k in q if not rohordner(k).is_dir()]
if fehlt:
    sys.exit(f"Ordner fehlen in data/raw: {', '.join(f'{k}/{q[k]['version']}' for k in fehlt)}")

zeilen = ["# Rohdaten (data/raw)", "",
          "Erzeugt von `scripts/rohdaten_index.py` aus `src/ci/gemeinsam/quellen.csv`. Nicht von Hand ändern.", "",
          "Ablage: `data/raw/<kürzel>/<version>/` (Version, die der Loader liest). Andere Versionen und Ungenutztes: "
          "`data/raw/_ungenutzt/`. Belege für den Sekretär: `data/reference/`. Alt → neu (Umzug 29.11.2026): "
          "`src/ci/gemeinsam/rohdaten_umzug.csv`.", "",
          "| Kürzel | Name | Themen | Version | Dateien | Loader |", "|---|---|---|---|---|---|"]
for k, z in sorted(q.items()):
    n = sum(1 for p in rohordner(k).rglob("*") if p.is_file() and p.name != ".DS_Store")
    zeilen.append(f"| `{k}` | {z['name']} | {z['themen']} | `{z['version']}` | {n} | `{z['loader']}` |")
ungenutzt = sorted(p.name for p in (ROHDATEN / "_ungenutzt").iterdir() if p.is_dir()) if (ROHDATEN / "_ungenutzt").is_dir() else []
zeilen += ["", f"Ungenutzt ({len(ungenutzt)} Quellen): " + ", ".join(f"`{u}`" for u in ungenutzt), ""]
ohne = sorted(p for p in ROHDATEN.iterdir() if p.is_dir() and p.name not in q and not p.name.startswith(("_", ".")))
zeilen += [f"## Ohne Zuordnung ({len(ohne)} Ordner)", "",
           "Liegen in `data/raw/`, stehen aber nicht in `quellen.csv`: Abholer, eigene Ablage des Loaders oder noch nicht geladen.", "",
           "| Ordner | Stände | Dateien | MB |", "|---|---|---|---|"]
for p in ohne:
    dateien = [f for f in p.rglob("*") if f.is_file() and f.name != ".DS_Store"]
    staende = sum(1 for d in p.iterdir() if d.is_dir())
    zeilen.append(f"| `{p.name}` | {staende or '–'} | {len(dateien)} | {sum(f.stat().st_size for f in dateien) / 1e6:.1f} |")
zeilen.append("")
(ROHDATEN / "INDEX.md").write_text("\n".join(zeilen), encoding="utf-8")

ansicht = REPO_ROOT / "data" / "nach_thema"
n_links = 0
for k, z in q.items():
    for t in [x.strip() for x in z["themen"].split(",") if x.strip()]:
        if t not in THEMEN:
            sys.exit(f"{k}: Thema {t!r} unbekannt")
        ordner = ansicht / f"{t}_{THEMEN[t]}"
        ordner.mkdir(parents=True, exist_ok=True)
        link = ordner / k
        if link.is_symlink():
            link.unlink()
        elif link.exists():
            sys.exit(f"{link} ist keine Verknüpfung, nichts überschrieben")
        os.symlink(os.path.relpath(ROHDATEN / k, ordner), link)
        n_links += 1
print(f"INDEX.md: {len(q)} Quellen · {len(ohne)} Ordner ohne Zuordnung · Themen-Ansicht: {n_links} Verknüpfungen in {ansicht.relative_to(REPO_ROOT)}")
