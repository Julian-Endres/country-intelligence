"""Großer Fragentest der Pilot-Suche (ab 05.12.2026, ersetzt teste_rollen.py für neue Testsätze).

Aufruf (Shell, Repo-Ordner, venv aktiv):
    python3 -m ci.suche.teste_fragen --export reports/suche/pilot/db_stand/metadaten_export.json testfragen_500_2026-12-05.csv
    ... --zeilen   # zusätzlich jede Frage mit Ergebnis

Spalten der Testdatei: frage, typ, bereich, erwartet_konzepte, erwartet_code, kommentar
Typen und was als richtig zählt:
  F  Fakt        Konzept richtig (oder ein Unterkonzept) und erwarteter Code an erster Stelle; TEIL = Code irgendwo
  V  Vergleich   wie F (die Länder sind für die Suche egal, das Maß zählt)
  Z  Zusammenhang  alle erwarteten Konzepte abgedeckt; TEIL = mindestens eines
  H  Hintergrund   wie Z (drei bis vier Konzepte, „Bigger Picture“)
  D  Daten ohne Konzept  erwarteter Code irgendwo in der Antwort (meist über den Volltext)
  L  Lücke       richtig, wenn die Suche Volltext oder ein Lücken-Thema meldet; FEHL = sicher klingende falsche Antwort
Abgedeckt heißt: Das Konzept oder eines seiner Unterkonzepte steht im Antwort-Label, oder ein gezeigter Code
gehört dort als haupt, variante oder teil dazu.
"""
import argparse
import collections
import csv

from ci.suche.ordner import testdatei
from ci.suche.suche_pilot import Pilot


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--export", required=True)
    ap.add_argument("--zeilen", action="store_true")
    ap.add_argument("datei")
    a = ap.parse_args()
    p = Pilot(a.export)
    fr = list(csv.DictReader(open(testdatei(a.datei), encoding="utf-8", newline="")))

    # Unterkonzepte je Konzept (inklusive sich selbst)
    def nachfahren(k):
        out = {k}
        for kind in p.kinder.get(k, []):
            out |= nachfahren(kind)
        return out

    code_konz = collections.defaultdict(set)
    for k, rows in p.konz_ind.items():
        for r in rows:
            if r["rolle"] in ("haupt", "variante", "teil"):
                code_konz[r["indicator_code"]].add(k)
    label_konz = {v["label_de"]: k for k, v in p.konzepte.items()}

    def gezeigt(r):
        ks = set()
        for teil in (r.get("label") or "").split(", "):
            if teil in label_konz:
                ks.add(label_konz[teil])
        if r["art"] == "thema":
            th = p.themen[r["thema"]]
            ks |= {k for k in th["konzepte_in_reihenfolge"].split(" | ") if k}
        for i in r["indikatoren"]:
            ks |= code_konz.get(i["code"], set())
        return ks

    fehler = [f for f in fr if f["typ"] not in "FVZHDL" or not f["typ"]]
    unbekannt = [k for f in fr for k in f["erwartet_konzepte"].split(" | ") if k and k.startswith("K_") and k not in p.konzepte]
    if fehler or unbekannt:
        sys.exit(f"Testdatei fehlerhaft: Typ {[(f['frage'], f['typ']) for f in fehler]}, unbekannte Konzepte {sorted(set(unbekannt))}")

    stat = collections.defaultdict(collections.Counter)
    bereich = collections.defaultdict(collections.Counter)
    for f in fr:
        r = p.suche(f["frage"])
        codes = [i["code"] for i in r["indikatoren"]]
        ks = gezeigt(r)
        erw = [k for k in f["erwartet_konzepte"].split(" | ") if k]
        t = f["typ"]
        if t in "FV":
            k_ok = all(nachfahren(k) & ks for k in erw)
            oben = bool(codes) and codes[0] == f["erwartet_code"]
            da = f["erwartet_code"] in codes
            marke = "OK" if k_ok and oben else ("TEIL" if da or k_ok else "FEHL")
            stat[t]["konzept"] += k_ok
            stat[t]["oben"] += oben
            stat[t]["irgendwo"] += da
        elif t in "ZH":
            n = sum(bool(nachfahren(k) & ks) for k in erw)
            marke = "OK" if n == len(erw) else ("TEIL" if n else "FEHL")
            stat[t]["abgedeckt"] += n
            stat[t]["erwartet"] += len(erw)
        elif t == "D":
            marke = "OK" if f["erwartet_code"] in codes else "FEHL"
        else:  # L
            luecke = r["art"] == "volltext" or (r["art"] == "thema" and r.get("typ") == "luecke")
            marke = "OK" if luecke else "FEHL"
        stat[t][marke] += 1
        stat[t]["n"] += 1
        bereich[f["bereich"]][marke] += 1
        bereich[f["bereich"]]["n"] += 1
        if a.zeilen:
            print(f"{marke:4} {t} {f['frage'][:60]:60} -> {r['art']}: {r['label'][:45]:45} | 1. {codes[0] if codes else '-'}"
                  + (f" | erwartet {f['erwartet_code']}" if f["erwartet_code"] else f" | erwartet {f['erwartet_konzepte']}"))

    print("\nJe Typ (OK / TEIL / FEHL von n)")
    namen = {"F": "Fakt", "V": "Vergleich", "Z": "Zusammenhang", "H": "Hintergrund", "D": "Daten ohne Konzept", "L": "Lücke"}
    for t in "FVZHDL":
        s = stat[t]
        if not s["n"]:
            continue
        zusatz = ""
        if t in "FV":
            zusatz = f" · Konzept richtig {s['konzept']} · Code oben {s['oben']} · Code in der Antwort {s['irgendwo']}"
        if t in "ZH":
            zusatz = f" · Konzepte abgedeckt {s['abgedeckt']} von {s['erwartet']}"
        print(f"  {namen[t]:20} {s['OK']:3} / {s['TEIL']:3} / {s['FEHL']:3} von {s['n']:3}{zusatz}")
    print("Je Bereich (OK / TEIL / FEHL von n)")
    for b, s in sorted(bereich.items()):
        print(f"  {b:6} {s['OK']:3} / {s['TEIL']:3} / {s['FEHL']:3} von {s['n']:3}")
    gesamt = sum(s["n"] for s in stat.values())
    ok = sum(s["OK"] for s in stat.values())
    print(f"Gesamt OK {ok} von {gesamt}")


if __name__ == "__main__":
    main()
