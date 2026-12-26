"""Test der Ländererkennung (11.12.2026, Backlog „Test der Ländererkennung und Meldung bei Ortswörtern ohne Treffer“).
Prüft je Frage: erkannte Länder (ISO3) und Gruppen (Alias) gegen `erwartet_region`, und die Ortsmeldungen
(`mehrdeutig:<wort>`, `unbekannt:<wort>`) gegen `erwartet_meldung`. Erwartungen sind vor dem ersten Lauf eingefroren.

Aufruf (Shell, Repo-Ordner, venv aktiv):  python3 -m ci.suche.teste_laender --export reports/suche/pilot/db_stand/metadaten_export.json [datei]
"""
import argparse
import csv
import re
from collections import defaultdict

from ci.suche.ordner import testdatei
from ci.suche.suche_pilot import Pilot

ap = argparse.ArgumentParser()
ap.add_argument("--export", required=True)
ap.add_argument("datei", nargs="?", default="testfragen_laender_2026-12-11.csv")
a = ap.parse_args()
p = Pilot(a.export)
with open(testdatei(a.datei), encoding="utf-8", newline="") as f:
    rows = list(csv.DictReader(f))

ok, je_art = 0, defaultdict(lambda: [0, 0])
for r in rows:
    treffer = p.region(r["frage"])
    # Vergleich über ISO3: Länder direkt, Gruppen über ihre Mitgliederliste (so zählen „Balkanstaaten“ und „Balkan“ gleich)
    gef = set()
    for t in treffer:
        gef |= set(t["iso3_liste"].split())
    meld = set(p.ortsmeldungen(r["frage"], treffer)) if hasattr(p, "ortsmeldungen") else set()
    erw = set(r["erwartet_region"].split()) if r["erwartet_region"] else set()
    if r["erwartet_region"] and not re.fullmatch(r"([A-Z]{3} ?)+", r["erwartet_region"]):
        erw = set(p.regionen[r["erwartet_region"].lower()]["iso3_liste"].split())
    erw_m = {x for x in r["erwartet_meldung"].split() if x}
    gut = gef == erw and meld == erw_m
    ok += gut
    je_art[r["art"]][0] += gut
    je_art[r["art"]][1] += 1
    kurz = lambda s: sorted(s) if len(s) <= 4 else f"{len(s)} Länder"  # noqa: E731
    zus = "" if gut else f"  (erwartet {kurz(erw)} {sorted(erw_m)}; gefunden {kurz(gef)} {sorted(meld)}; Treffer {[x['alias'] for x in treffer]})"
    print(("OK   " if gut else "FEHL ") + f"{r['frage'][:58]:58s}{zus}")
print("\nJe Art (OK von n)")
for art, (g, n) in je_art.items():
    print(f"  {art:14s} {g:3d} von {n}")
print(f"Gesamt OK {ok} von {len(rows)}")
