"""Prüft begriffe_indikatoren.csv und begriffe_woerter.csv gegen docs/ROLLEN_REGELN.md (R1-R12).

Aufruf (Shell, Repo-Ordner, venv aktiv):
    python3 -m ci.suche.pruefe_rollen --export reports/suche/pilot/db_stand/metadaten_export.json
    python3 -m ci.suche.pruefe_rollen --export ... --korrigieren   # R3/R4 anwenden, messart schreiben

Geprüft wird die Arbeitskopie in reports/suche/pilot/. Ohne --korrigieren wird nichts geschrieben. Harte Verstöße enden mit Exit-Code 1.
Mit --korrigieren: Backup muss vorher existieren (backup_*/begriffe_indikatoren.csv), jede Änderung
steht in rollen_aenderungen.csv (alt, neu, Regel, Grund).
"""
import argparse
import collections
import csv
import json
import re
import sys

from ci.suche.ordner import CODE, WORK
from ci.suche.suche_pilot import tokens  # dieselbe Funktion wie die Suche (Leseregel = Prüfregel)

ROLLEN = ["haupt", "variante", "teil", "verwandt", "nicht_gleich"]
MAX_HAUPT = 3
MIN_LAENDER = 100
MIN_JAHR = 2015
# Konzepte, in denen die Altersgruppe selbst das Maß ist (R4 Alter gilt dort nicht)
ALTER_IST_MASS = {"K_ALTERSSTRUKTUR", "K_GEBURTEN"}
STADT_LAND_IST_MASS = {"K_STADT_LAND"}

RE_SEX = re.compile(r"\.(FE|MA)(\.|$)|:(men|women)$")
RE_ALTER = re.compile(r"\.(\d{4}|\d{2}UP)\.|:age\d")
RE_STADT_LAND = re.compile(r"\.(RU|UR)\.")
RE_EINKOMMEN_GRUPPE = re.compile(r":(low|middle|high)_income$")


def messart(i):
    """Messart aus Einheit und Name. Veränderung und pro Kopf zählen auch im Namen
    („Real GDP per capita“ hat die Einheit „2011 international dollars“), Anteil und absolut nur aus der Einheit."""
    u = (i.get("unit") or "").lower()
    n = (i.get("name") or "").lower()
    beides = u + " | " + n
    if re.search(r"annual % change|percent per year|fraction per year|percent change|growth \(annual|% change", beides):
        return "veraenderung"
    if re.search(r"per capita|/capita|per person|per 1,?000|per 100,?000|per woman|per 100 |per sq\.|per million|per female birth", beides):
        return "pro_kopf"
    if u:
        if re.search(r"percent|%|share|fraction|dependents per 100", u):
            return "anteil"
        return "absolut"
    return "index"


def untergruppe(kid, code):
    if RE_SEX.search(code):
        return "Geschlecht"
    if RE_EINKOMMEN_GRUPPE.search(code):
        return "Einkommensgruppe"
    if kid not in ALTER_IST_MASS and RE_ALTER.search(code):
        return "Altersgruppe"
    if kid not in STADT_LAND_IST_MASS and RE_STADT_LAND.search(code):
        return "Stadt/Land"
    return None


def lies(name, ordner=WORK):
    with open(ordner / name, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--export", required=True)
    ap.add_argument("--korrigieren", action="store_true")
    a = ap.parse_args()
    exp = {i["indicator_code"]: i for i in json.load(open(a.export, encoding="utf-8"))["indicators"]}
    rows = lies("begriffe_indikatoren.csv")
    kz = lies("begriffe_konzepte.csv")
    konzepte = {k["konzept_id"] for k in kz}
    oberbegriff = {k["konzept_id"]: (k.get("oberbegriff") or "") for k in kz}
    eltern = {ob for ob in oberbegriff.values() if ob}
    ausnahmen = {(x["konzept_id"], x["indicator_code"]): x["grund"] for x in lies("ROLLEN_AUSNAHMEN.csv", CODE)}
    hart, warn, aend = [], [], []

    # R6, R1
    for x in rows:
        i = exp.get(x["indicator_code"])
        if not i or i["status"] != "active":
            hart.append(("R6", x["konzept_id"], x["indicator_code"], "nicht aktiv oder fehlt im Export"))
        if x["rolle"] not in ROLLEN:
            hart.append(("R1", x["konzept_id"], x["indicator_code"], f"Rolle {x['rolle']!r}"))
        if x["konzept_id"] not in konzepte:
            hart.append(("R1", x["konzept_id"], x["indicator_code"], "Konzept fehlt in begriffe_konzepte.csv"))
        x["messart"] = messart(i or {})
    paare = collections.Counter((x["konzept_id"], x["indicator_code"]) for x in rows)
    hart += [("R1", k, c, f"{n}-mal im Konzept") for (k, c), n in paare.items() if n > 1]
    if hart:
        for h in hart:
            print("HART", *h)
        sys.exit(1)

    def setze(x, neu, regel, grund):
        aend.append({"konzept_id": x["konzept_id"], "indicator_code": x["indicator_code"], "alt": x["rolle"], "neu": neu, "regel": regel, "grund": grund})
        x["rolle"] = neu

    # R4 Untergruppe nie haupt/variante
    for x in rows:
        g = untergruppe(x["konzept_id"], x["indicator_code"])
        if g and x["rolle"] in ("haupt", "variante") and (x["konzept_id"], x["indicator_code"]) not in ausnahmen:
            if a.korrigieren:
                setze(x, "teil", "R4", f"Untergruppe ({g})")
            else:
                warn.append(("R4", x["konzept_id"], x["indicator_code"], f"Untergruppe ({g}) als {x['rolle']}"))

    # R3 höchstens ein haupt je Messart, höchstens 3 je Konzept
    def rang(x):
        i = exp[x["indicator_code"]]
        return (-(i.get("n_countries") or 0), -(i.get("last_year") or 0))

    by = collections.defaultdict(list)
    for x in rows:
        by[x["konzept_id"]].append(x)
    for kid, zs in by.items():
        hs = [x for x in zs if x["rolle"] == "haupt"]
        je_art = collections.defaultdict(list)
        for x in hs:
            je_art[x["messart"]].append(x)
        for art, gruppe in je_art.items():
            if len(gruppe) <= 1:
                continue
            gruppe.sort(key=rang)
            fest = [x for x in gruppe if (kid, x["indicator_code"]) in ausnahmen]
            bleibt = fest or gruppe[:1]
            for x in gruppe:
                if x in bleibt:
                    continue
                grund = f"zweiter haupt der Messart {art}; bleibt: {', '.join(b['indicator_code'] for b in bleibt)}"
                if a.korrigieren:
                    setze(x, "variante", "R3", grund)
                else:
                    warn.append(("R3", kid, x["indicator_code"], grund))
        hs = sorted([x for x in zs if x["rolle"] == "haupt"], key=rang)
        if len(hs) > MAX_HAUPT:
            for x in hs[MAX_HAUPT:]:
                if (kid, x["indicator_code"]) in ausnahmen:
                    continue
                if a.korrigieren:
                    setze(x, "variante", "R3", f"mehr als {MAX_HAUPT} haupt")
                else:
                    warn.append(("R3", kid, x["indicator_code"], f"mehr als {MAX_HAUPT} haupt"))

    # R2, R5 (nach Korrektur prüfen)
    # R2: jedes Konzept ohne Unterkonzepte braucht einen haupt (ein Oberbegriff erbt die haupt der Unterkonzepte)
    for kid in konzepte:
        if kid in eltern:
            continue
        if not any(x["konzept_id"] == kid and x["rolle"] == "haupt" for x in rows):
            hart.append(("R2", kid, "", "kein haupt"))
    # R9: Hierarchie (D3) - Oberbegriff existiert, kein Kreis, höchstens 3 Ebenen
    for kid, ob in oberbegriff.items():
        if ob and ob not in konzepte:
            hart.append(("R9", kid, "", f"Oberbegriff {ob} fehlt"))
            continue
        tiefe, k, gesehen = 1, kid, {kid}
        while oberbegriff.get(k):
            k = oberbegriff[k]
            if k in gesehen:
                hart.append(("R9", kid, "", "Kreis in der Hierarchie"))
                break
            gesehen.add(k)
            tiefe += 1
        if tiefe > 3:
            hart.append(("R9", kid, "", f"{tiefe} Ebenen"))
    for x in rows:
        if x["rolle"] == "nicht_gleich" and not x["nicht_verwechseln_leitfaden"].strip():
            hart.append(("R5", x["konzept_id"], x["indicator_code"], "nicht_gleich ohne Hinweis"))

    # R7, R8 Warnungen
    hz = collections.Counter(x["indicator_code"] for x in rows if x["rolle"] == "haupt")
    for x in rows:
        if x["rolle"] != "haupt":
            continue
        i = exp[x["indicator_code"]]
        if (i.get("n_countries") or 0) < MIN_LAENDER:
            warn.append(("R7", x["konzept_id"], x["indicator_code"], f"nur {i.get('n_countries')} Länder"))
        if (i.get("last_year") or 0) < MIN_JAHR:
            warn.append(("R7", x["konzept_id"], x["indicator_code"], f"letztes Jahr {i.get('last_year')}"))
        if hz[x["indicator_code"]] > 1:
            warn.append(("R8", x["konzept_id"], x["indicator_code"], f"in {hz[x['indicator_code']]} Konzepten haupt"))

    # R10, R11 Suchwörter (Revision 05.12.): Integrität der Wortliste
    ws = lies("begriffe_woerter.csv")
    for w in ws:
        if w["konzept_id"] not in konzepte:
            hart.append(("R1", w["konzept_id"], "", f"Wort {w['wort']!r}: Konzept fehlt"))
        roh, rest = w["wort"].split(), tokens(w["wort"])
        # S9: Eine Phrase nur aus weichen Stoppwörtern („Menschen leben“) trifft im Rückfall und ist gewollt.
        if not rest and not tokens(w["wort"], weich=True):
            warn.append(("R10", w["konzept_id"], "", f"Phrase {w['wort']!r} trifft nie (nur Stoppwörter)"))
        elif len(roh) >= 3 and len(rest) == 1:
            warn.append(("R10", w["konzept_id"], "", f"Phrase {w['wort']!r} schrumpft auf ein Wort {rest}"))
    doppelt = collections.defaultdict(set)
    for w in ws:
        doppelt[w["wort"].lower()].add(w["konzept_id"])
    for wort, ks in sorted(doppelt.items()):
        if len(ks) > 1:
            warn.append(("R11", " | ".join(sorted(ks)), "", f"Wort {wort!r} in {len(ks)} Konzepten"))

    # R12 Themen verweisen nur auf vorhandene Konzepte
    th = lies("themen.csv")
    for t, n in collections.Counter(x["thema_id"] for x in th).items():
        if n > 1:
            hart.append(("R12", t, "", f"thema_id {n}-mal"))
    for x in th:
        for k in x["konzepte_in_reihenfolge"].split(" | "):
            if k and k not in konzepte:
                hart.append(("R12", x["thema_id"], "", f"Konzept {k} fehlt"))

    for h in hart:
        print("HART", *h)
    for w in warn:
        print("WARN", *w)
    print("Zeilen", len(rows), "| Rollen", dict(collections.Counter(x["rolle"] for x in rows)),
          "| Messart", dict(collections.Counter(x["messart"] for x in rows)),
          "| hart", len(hart), "| Warnungen", len(warn), "| Änderungen", len(aend))
    if a.korrigieren:
        if hart:
            print("ABBRUCH: harte Verstöße, nichts geschrieben")
            sys.exit(1)
        if not list(WORK.glob("backup_*/begriffe_indikatoren.csv")):
            print("ABBRUCH: kein Backup gefunden, nichts geschrieben")
            sys.exit(1)
        felder = list(rows[0].keys())
        with open(WORK / "begriffe_indikatoren.csv", "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=felder)
            w.writeheader()
            w.writerows(rows)
        with open(WORK / "rollen_aenderungen.csv", "w", encoding="utf-8", newline="") as f:
            w = csv.DictWriter(f, fieldnames=["konzept_id", "indicator_code", "alt", "neu", "regel", "grund"])
            w.writeheader()
            w.writerows(aend)
        print("geschrieben: begriffe_indikatoren.csv, rollen_aenderungen.csv")
    sys.exit(1 if hart else 0)


if __name__ == "__main__":
    main()
