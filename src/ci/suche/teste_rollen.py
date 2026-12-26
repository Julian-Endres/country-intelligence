"""Testet Rollen: Landet die Frage beim erwarteten Konzept, und steht der erwartete haupt-Code oben?
Aufruf (Repo-Ordner, venv aktiv): python3 -m ci.suche.teste_rollen --export reports/suche/pilot/db_stand/metadaten_export.json testfragen_rollen_2026-12-05.csv"""
import argparse, csv

from ci.suche.ordner import testdatei
from ci.suche.suche_pilot import Pilot

ap = argparse.ArgumentParser(); ap.add_argument("--export", required=True); ap.add_argument("datei")
a = ap.parse_args()
p = Pilot(a.export)
fr = list(csv.DictReader(open(testdatei(a.datei), encoding="utf-8", newline="")))
n = {"konzept": 0, "oben": 0, "irgendwo": 0}
for f in fr:
    r = p.suche(f["frage"])
    codes = [i["code"] for i in r["indikatoren"]]
    rolle = {i["code"]: i["rolle"] for i in r["indikatoren"]}
    # richtig, wenn das erwartete Konzept oder eines seiner Unterkonzepte (D3) genannt wird
    erlaubt = {f["erwartet_konzept"]}
    for k in list(p.konzepte):
        x = k
        while p.konzepte[x].get("oberbegriff"):
            x = p.konzepte[x]["oberbegriff"]
            if x == f["erwartet_konzept"]:
                erlaubt.add(k)
    k_ok = r["art"] == "konzept" and any(p.konzepte[k]["label_de"] in r["label"] for k in erlaubt)
    oben = bool(codes) and codes[0] == f["erwartet_haupt"]
    da = f["erwartet_haupt"] in codes
    n["konzept"] += k_ok; n["oben"] += oben; n["irgendwo"] += da
    marke = "OK  " if k_ok and oben else ("TEIL" if da else "FEHL")
    print(f"{marke} {f['frage'][:55]:55} -> {r['art']}: {r['label'][:40]:40} | 1. {codes[0] if codes else '-':30} | erwartet {f['erwartet_haupt']} ({rolle.get(f['erwartet_haupt'], 'fehlt')})")
print(f"\nKonzept richtig {n['konzept']}/{len(fr)} · erwarteter Code an erster Stelle {n['oben']}/{len(fr)} · erwarteter Code in der Antwort {n['irgendwo']}/{len(fr)}")
