"""
wdi.py — Weltbank (WB), alle aktiven WB:-Indikatoren über die API (CI-106, CI-14)
==================================================================================
Quelle:  World Bank Indicators API v2, api.worldbank.org/v2
Ziel:    indicators (source_id aus sources.short_code = 'WB')
Ersetzt: 11 alte WB-Skripte (historical, infrastructure, media, resource_rents, wb/legacy/*), am 29.11.2026 nach
         der Abnahme entfernt. governance.py bleibt als Herkunftsnachweis der 6 WGI-Codes (siehe dort).

Aufruf (Shell, Repo-Wurzel, venv aktiv)
---------------------------------------
  caffeinate -i python3 -u -m ci.loader.wb.wdi --trocken | tee -a logs/<datum>_wb_trocken.log
      lädt alle Codes herunter, speichert Rohdaten, prüft, vergleicht mit der DB, schreibt NICHTS.
      Liest die DB nur als ci_agent_readonly. Ein Abbruch am selben Tag macht beim nächsten
      Aufruf dort weiter (vorhandene Rohdateien werden wiederverwendet, das steht im Log).
  python3 -m ci.loader.wb.wdi --trocken --limit 3
      Testlauf mit den ersten 3 Codes.
  python3 -m ci.loader.wb.wdi --trocken --rohdaten <datum>
      Vergleich erneut aus gespeicherten Rohdaten, ohne Netz.
  python3 -m ci.loader.wb.wdi --rohdaten <datum>
      schreibt (nur Julian): nur aus gespeicherten Rohdaten, deren Trockenlauf-Bericht existiert;
      alles oder nichts, eine Transaktion.

Entscheidungen (docs/ENTSCHEIDUNGEN.md)
---------------------------------------
- Zeitraum ab 1960 bis zum laufenden Jahr (29.11.2026; vorher 2000–2024).
- ON CONFLICT … DO UPDATE, Revisionen der Weltbank werden übernommen (29.11.2026).
- WGI (CC/GE/PV/RL/RQ/VA.EST) nicht über diesen Weg, known_issue bis zu eigenem Ladeweg (29.11.2026).

Pflichten aus docs/PIPELINE_STANDARD.md
---------------------------------------
P1 Rohdaten je Code nach data/raw/wb/<datum>/<CODE>.json (Metadaten + alle Seiten wie geliefert),
   Länderliste der WB nach laender.json.
P2/P3 0 Bytes, leere Liste oder Fehlermeldung im JSON sind Fehler. Wiederholt wird nur bei
   Verbindungsfehler, Zeitüberschreitung, 429 und 5xx, höchstens 3-mal; 4xx nie.
P5/P6 Zwei Stufen, Vergleich je Code: neu / Wert geändert / nur Status geändert / gleich / nur in DB.
P8 Genau eine Zeile je Land, Code, Jahr, sonst Abbruch.
P9 Länder nur über das Länder-Modul (art="iso3", Liste listen/WB.csv). Aggregate der WB
   (region.id = "NA" in laender.json) werden gezählt und namentlich in den Bericht geschrieben.
   Unbekannter Code → Abbruch mit vollständiger Liste.
P10 Nicht numerische Werte und nicht jährliche Zeitangaben → Fehler mit Beispiel.
   Werte von genau 0 sind Werte (Fehler der alten Loader: `if iso_code and value`).
   Ausnahme NULL_HEISST_FEHLT: In sechs Codes liefert die WB 0 statt „kein Wert“ (Befund 23.12.2026).
   Diese Nullen werden nicht geladen, sondern als null_als_fehlt gezählt und in den Bericht geschrieben.
P11 Ist ein Code fehlerhaft, wird nichts geschrieben.
P12/P13 DO UPDATE nur bei echter Änderung, getrennt gezählt (RETURNING xmax = 0).
P14 Werte, die die WB nicht mehr liefert, bleiben stehen; Liste nach reports/…/nur_in_db.csv.
P15 Quelle und Metadaten legt der Loader nicht an. Die Code-Liste kommt aus indicator_metadata
   (Quelle WB, status active), abzüglich AUSGESCHLOSSEN.
P16/P17 sources.loaded_at/loaded_version setzen, indicator_coverage auffrischen.
P18 obs_status: leer → A; andere Kennzeichen nur, wenn bekannt (A/E/P/F), sonst Fehler.
P19 time_period = Jahr als Text.
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import json
import logging
import math
import os
import sys
import time
from collections import Counter
from pathlib import Path

import requests
from dotenv import load_dotenv

from ci.gemeinsam.laender.zuordnung import LaenderFehler, Zuordnung
from ci.gemeinsam.pfade import REPO_ROOT, ROHDATEN

load_dotenv()
log = logging.getLogger("wb.wdi")

SOURCE_CODE = "WB"
PREFIX = "WB:"
RAW_DIR = ROHDATEN / "wb"
REPORT_DIR = REPO_ROOT / "reports"
JAHR_VON = 1960
USER_AGENT = "country-intelligence-loader/1.0 (+python-requests)"
LAENDER_URL = "https://api.worldbank.org/v2/country?format=json&per_page=500"
META_URL = "https://api.worldbank.org/v2/indicator/{code}?format=json"
DATA_URL = ("https://api.worldbank.org/v2/country/all/indicator/{code}"
            "?format=json&date={von}:{bis}&per_page=20000&page={page}&source={source}")
STATUS_ERLAUBT = {"A", "E", "P", "F"}
KONTROLLLAENDER = ["BOL", "DEU", "USA", "JPN", "NGA"]

# Codes mit Metadaten-Eintrag, die dieser Weg bewusst NICHT lädt. Jeder mit Grund.
AUSGESCHLOSSEN = {
    "WB:CC.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:GE.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:PV.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:RL.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:RQ.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:VA.EST": "WGI, nur noch im WDI-Archiv (CI-118); known_issue, eigener Ladeweg nach v1.0",
    "WB:poverty_3_day": "kein WB-API-Code, über OWID bezogen, deprecated (CI-8)",
}

# Codes, in denen eine exakte 0 „kein Wert“ bedeutet (23.12.2026, geprüft an der DB-Kopie vom 22.12.: alle 278 Nullen
# dieser Codes sind Lücken, z. B. Venezuela 1991–2011 ohne Landwirtschaft, Industrie und Dienste). Nur diese sechs.
NULL_HEISST_FEHLT = {
    "WB:NE.GDI.TOTL.CD", "WB:NE.GDI.TOTL.ZS",
    "WB:NV.AGR.TOTL.ZS", "WB:NV.IND.MANF.ZS", "WB:NV.IND.TOTL.ZS", "WB:NV.SRV.TOTL.ZS",
}


class LadeFehler(Exception):
    pass


# ─── DB ───────────────────────────────────────────────────────────────────────

def verbinde(schreiben: bool):
    """Trockenlauf: nur lesender Zugang (kann physisch nichts schreiben). Schreiben: DB_USER."""
    import psycopg2
    if schreiben:
        user, pw = os.getenv("DB_USER"), os.getenv("DB_PASSWORD")
    else:
        user, pw = os.getenv("DB_AGENT_USER"), os.getenv("DB_AGENT_PASSWORD")
    if not user:
        sys.exit(("DB_USER" if schreiben else "DB_AGENT_USER") + " fehlt in .env")
    conn = psycopg2.connect(host=os.getenv("DB_HOST"), port=os.getenv("DB_PORT"),
                            database=os.getenv("DB_NAME"), user=user, password=pw)
    if not schreiben:
        conn.set_session(readonly=True)
    return conn


def lade_codes(cur) -> tuple[int, list[str], dict[str, str]]:
    """source_id, zu ladende Codes, ausgeschlossene Codes (mit Grund), die in der DB stehen."""
    cur.execute("SELECT id FROM sources WHERE short_code = %s", (SOURCE_CODE,))
    r = cur.fetchone()
    if not r:
        sys.exit(f"Quelle {SOURCE_CODE} fehlt in sources. Der Loader legt sie nicht an.")
    source_id = r[0]
    cur.execute("""SELECT indicator_code, status FROM indicator_metadata
                   WHERE source_id = %s AND indicator_code LIKE %s ORDER BY indicator_code""",
                (source_id, PREFIX + "%"))
    zeilen = cur.fetchall()
    if not zeilen:
        sys.exit("Keine WB-Codes in indicator_metadata. Leeres Ergebnis ist ein Befund, Abbruch.")
    aktiv = [c for c, s in zeilen if s == "active"]
    nicht_aktiv = {c: f"status {s}" for c, s in zeilen if s != "active"}
    ausgeschlossen = {c: AUSGESCHLOSSEN[c] for c in aktiv if c in AUSGESCHLOSSEN}
    ausgeschlossen.update(nicht_aktiv)
    codes = [c for c in aktiv if c not in AUSGESCHLOSSEN]
    return source_id, codes, ausgeschlossen


def lade_alt(cur, code: str, source_id: int) -> dict:
    cur.execute("""SELECT iso_numeric, time_period, value, obs_status FROM indicators
                   WHERE indicator_code = %s AND source_id = %s""", (code, source_id))
    return {(r[0], r[1]): (r[2], (r[3] or "").strip()) for r in cur.fetchall()}


# ─── Abruf (P1–P3) ────────────────────────────────────────────────────────────

def hole_json(url: str):
    letzter = None
    for versuch in range(1, 4):
        try:
            r = requests.get(url, headers={"User-Agent": USER_AGENT}, timeout=120)
        except requests.RequestException as e:          # Verbindung, Zeitüberschreitung
            letzter = f"{type(e).__name__}: {e}"
        else:
            if r.status_code == 429 or r.status_code >= 500:
                letzter = f"HTTP {r.status_code}"
            elif r.status_code >= 400:
                raise LadeFehler(f"HTTP {r.status_code} (keine Wiederholung bei 4xx): {url}")
            elif not r.content:
                raise LadeFehler(f"HTTP {r.status_code}, 0 Bytes: {url}")
            else:
                try:
                    return r.json()
                except ValueError:
                    raise LadeFehler(f"Antwort ist kein JSON ({len(r.content)} Bytes, "
                                     f"Content-Type {r.headers.get('Content-Type')}): {r.text[:200]!r}")
        log.warning(f"  Versuch {versuch}/3 fehlgeschlagen: {letzter}")
        time.sleep(5 * versuch)
    raise LadeFehler(f"nach 3 Versuchen gescheitert ({letzter}): {url}")


def api_meldung(data) -> str | None:
    """Die WB-API meldet Fehler mit HTTP 200 als [{"message": [...]}]. None = keine Fehlermeldung."""
    if isinstance(data, list) and data and isinstance(data[0], dict) and "message" in data[0]:
        return json.dumps(data[0]["message"], ensure_ascii=False)[:300]
    if not isinstance(data, list) or len(data) < 2:
        return f"unerwartete Form: {str(data)[:200]}"
    return None


def lade_laender(ordner: Path, offline: bool) -> list[dict]:
    pfad = ordner / "laender.json"
    if not pfad.exists():
        if offline:
            raise LadeFehler(f"{pfad.relative_to(REPO_ROOT)} fehlt")
        data = hole_json(LAENDER_URL)
        if (m := api_meldung(data)):
            raise LadeFehler(f"Länderliste: {m}")
        kopf = data[0]
        if int(kopf.get("pages") or 1) != 1:
            raise LadeFehler(f"Länderliste hat {kopf.get('pages')} Seiten, erwartet 1 (per_page erhöhen)")
        pfad.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
    data = json.loads(pfad.read_text(encoding="utf-8"))
    eintraege = data[1] or []
    if len(eintraege) != int(data[0].get("total") or -1):
        raise LadeFehler(f"Länderliste: {len(eintraege)} Einträge, Kopf sagt {data[0].get('total')}")
    return eintraege


def aggregat_ids(laender: list[dict]) -> dict[str, str]:
    """WB-Aggregate (region.id = NA): iso2-Code und ISO3-Code → Name."""
    out = {}
    for e in laender:
        if (e.get("region") or {}).get("id") == "NA":
            for k in (e.get("iso2Code"), e.get("id")):
                if k:
                    out[k] = e.get("name", "")
    if not out:
        raise LadeFehler("Länderliste ohne Aggregate (region.id = NA) – Form der API geändert?")
    return out


def lade_code(code: str, ordner: Path, offline: bool, bis: int) -> dict:
    """Rohdatei eines Codes lesen oder (falls nicht vorhanden) abrufen und speichern."""
    api_code = code[len(PREFIX):]
    pfad = ordner / f"{api_code}.json"
    if pfad.exists():
        log.info(f"  Rohdatei vorhanden, wird wiederverwendet: {pfad.relative_to(REPO_ROOT)}")
    elif offline:
        raise LadeFehler(f"Rohdatei fehlt: {pfad.relative_to(REPO_ROOT)}")
    else:
        meta = hole_json(META_URL.format(code=api_code))
        if (m := api_meldung(meta)) or not meta[1]:
            raise LadeFehler(f"Metadaten-Abruf: {m or 'leere Liste'}")
        quelle = str(((meta[1][0].get("source") or {}).get("id")) or "")
        if not quelle:
            raise LadeFehler("Metadaten ohne source.id")
        seiten, page, pages = [], 1, 1
        while page <= pages:
            data = hole_json(DATA_URL.format(code=api_code, von=JAHR_VON, bis=bis, page=page, source=quelle))
            if (m := api_meldung(data)):
                raise LadeFehler(f"Datenabruf Seite {page} (source {quelle}): {m}")
            pages = int(data[0].get("pages") or 1)
            seiten.append(data)
            page += 1
            time.sleep(0.3)
        roh = {"code": code, "abgerufen": dt.datetime.now().isoformat(timespec="seconds"),
               "zeitraum": f"{JAHR_VON}:{bis}", "api_source": quelle, "meta": meta, "seiten": seiten}
        tmp = pfad.with_suffix(".tmp")
        tmp.write_text(json.dumps(roh, ensure_ascii=False), encoding="utf-8")
        tmp.rename(pfad)                       # erst vollständig, dann sichtbar
        log.info(f"  Rohdaten: {pfad.relative_to(REPO_ROOT)} ({pfad.stat().st_size:,} Bytes)")
    if pfad.stat().st_size == 0:
        raise LadeFehler(f"Rohdatei ist leer: {pfad.name}")
    return json.loads(pfad.read_text(encoding="utf-8"))


# ─── Prüfen und Zuordnen (P7–P10, P18) ────────────────────────────────────────

def parse(roh: dict, aggregate: dict[str, str], z: Zuordnung) -> tuple[dict, Counter, Counter]:
    """→ {(iso_numeric, jahr): (wert, status)}, Bericht, gesehene Aggregate (Name → Zeilen)."""
    code = roh["code"]
    seiten = roh["seiten"]
    kopf = seiten[0][0]
    total = int(kopf.get("total") or 0)
    beob = [o for s in seiten for o in (s[1] or [])]
    if len(beob) != total:
        raise LadeFehler(f"{code}: {len(beob)} Beobachtungen, Kopf sagt {total} (Seiten unvollständig?)")
    if total == 0:
        raise LadeFehler(f"{code}: 0 Beobachtungen – leeres Ergebnis ist ein Fehler")

    bericht, agg_gesehen = Counter(), Counter()
    roh_paare, gueltig = [], []
    for o in beob:
        land_id = ((o.get("country") or {}).get("id") or "").strip()
        iso3 = (o.get("countryiso3code") or "").strip()
        jahr = str(o.get("date") or "").strip()
        if land_id in aggregate or iso3 in aggregate:
            agg_gesehen[aggregate.get(land_id) or aggregate.get(iso3)] += 1
            bericht["aggregat_zeilen"] += 1
            continue
        if not jahr.isdigit() or len(jahr) != 4:
            raise LadeFehler(f"{code}: Zeitangabe nicht jährlich: {jahr!r} ({iso3 or land_id})")
        if not iso3:
            raise LadeFehler(f"{code}: Beobachtung ohne countryiso3code und kein Aggregat: "
                             f"{json.dumps(o.get('country'), ensure_ascii=False)} {jahr}")
        wert = o.get("value")
        if wert is None:
            bericht["ohne_wert"] += 1
            continue
        if isinstance(wert, bool) or not isinstance(wert, (int, float)):
            raise LadeFehler(f"{code}: Wert nicht numerisch: {wert!r} ({iso3} {jahr})")
        if not math.isfinite(float(wert)):
            raise LadeFehler(f"{code}: Wert nicht endlich: {wert!r} ({iso3} {jahr})")
        if wert == 0 and code in NULL_HEISST_FEHLT:
            bericht["null_als_fehlt"] += 1
            continue
        status = (o.get("obs_status") or "").strip().upper() or "A"
        if status not in STATUS_ERLAUBT:
            raise LadeFehler(f"{code}: obs_status {status!r} unbekannt ({iso3} {jahr}), Abbildung klären (#86)")
        roh_paare.append((iso3, int(jahr)))
        gueltig.append((iso3, jahr, float(wert), status))

    z.pruefe_alle(roh_paare)                    # Abbruch mit vollständiger Liste (P9)
    out, mehrfach = {}, []
    for iso3, jahr, wert, status in gueltig:
        iso = z.iso_numeric(iso3, int(jahr))
        if iso is None:
            bericht["laut_liste_verworfen"] += 1
            continue
        key = (iso, jahr)
        if key in out:
            mehrfach.append((iso3, jahr))
            continue
        out[key] = (wert, status)
        bericht["status_" + status] += 1
        if wert == 0:
            bericht["werte_null"] += 1
    if mehrfach:
        raise LadeFehler(f"{code}: {len(mehrfach)} Land-Jahre mehrfach, z. B. {mehrfach[:5]}")
    if not out:
        raise LadeFehler(f"{code}: 0 Werte nach Zuordnung")
    jahre = sorted(int(k[1]) for k in out)
    bericht.update(zeilen=len(out), laender=len({k[0] for k in out}), von=jahre[0], bis=jahre[-1])
    return out, bericht, agg_gesehen


def gleich(a, b) -> bool:
    """Exakt wie das SQL beim Schreiben (IS DISTINCT FROM), damit beide Stufen gleich zählen (P13).
    Bis 29.11. 21:00 galt hier eine Toleranz von 1e-9; dadurch zählte das Schreiben 72.184
    statt 55.937 geänderte Werte."""
    if a is None or b is None:
        return a is b
    return float(a) == float(b)


def vergleiche(alt: dict, neu: dict) -> tuple[Counter, list, list]:
    """Zählung je Klasse, Liste der geänderten Werte, Liste der Schlüssel nur in der DB."""
    c, geaendert = Counter(), []
    for k, (w, s) in neu.items():
        if k not in alt:
            c["neu"] += 1
        elif not gleich(alt[k][0], w):
            c["wert_geaendert"] += 1
            geaendert.append((k, alt[k][0], w))
        elif alt[k][1] != s:
            c["nur_status_geaendert"] += 1
        else:
            c["gleich"] += 1
    nur_db = sorted(set(alt) - set(neu))
    c["nur_in_db"] = len(nur_db)
    c["db_vorher"] = len(alt)
    return c, geaendert, nur_db


def rel(a, b) -> float:
    basis = max(abs(a or 0), abs(b or 0))
    return abs((a or 0) - (b or 0)) / basis if basis else 0.0


# ─── Bericht ──────────────────────────────────────────────────────────────────

def schreibe_bericht(out: Path, datum: str, je_code: list[dict], geaendert: list, nur_db: list,
                     fehler: dict, ausgeschlossen: dict, agg: Counter, laender_text: str,
                     kontrolle: Counter, iso3_von: dict, limit: int) -> None:
    out.mkdir(parents=True, exist_ok=True)
    if je_code:
        with (out / "je_code.csv").open("w", newline="", encoding="utf-8") as f:
            w = csv.DictWriter(f, fieldnames=list(je_code[0]))
            w.writeheader()
            w.writerows(je_code)
    with (out / "geaendert.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["indicator_code", "iso3", "jahr", "alt", "neu", "rel_abweichung"])
        for code, (iso, jahr), a, n in sorted(geaendert, key=lambda x: -rel(x[2], x[3])):
            w.writerow([code, iso3_von.get(iso, iso), jahr, a, n, round(rel(a, n), 6)])
    with (out / "nur_in_db.csv").open("w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(["indicator_code", "iso3", "jahr"])
        for code, (iso, jahr) in nur_db:
            w.writerow([code, iso3_von.get(iso, iso), jahr])

    s = lambda k: sum(int(e.get(k) or 0) for e in je_code)
    md = [f"# WB-Trockenlauf {datum}", "",
          f"**{len(je_code)} Codes geprüft, {len(fehler)} fehlerhaft, {len(ausgeschlossen)} ausgeschlossen.**"
          + (f" Testlauf mit --limit {limit}." if limit else ""), "",
          "## Vergleich neu gegen alt (alle Codes)",
          f"- neu (fehlt bisher): {s('neu'):,}", f"- Wert geändert: {s('wert_geaendert'):,} (Liste: geaendert.csv)",
          f"- nur Status geändert: {s('nur_status_geaendert'):,}", f"- gleich: {s('gleich'):,}",
          f"- nur in der DB (WB liefert nicht mehr, bleibt stehen, P14): {s('nur_in_db'):,} (nur_in_db.csv)",
          f"- Werte von genau 0 in der Lieferung: {s('werte_null'):,} (alte Loader haben sie teils verworfen)",
          f"- Nullen, die „kein Wert“ bedeuten, nicht geladen (NULL_HEISST_FEHLT): {s('null_als_fehlt'):,}",
          "", "## Kontrollländer (Werte über alle Codes, Klasse → Anzahl)"]
    for l in KONTROLLLAENDER:
        md.append(f"- {l}: " + ", ".join(f"{k} {v:,}" for (land, k), v in sorted(kontrolle.items()) if land == l))
    md += ["", "## Länder", laender_text, "",
           f"Aggregate der WB (gezählt, nicht geladen): {len(agg)} – " + ", ".join(sorted(a for a in agg if a))]
    if ausgeschlossen:
        md += ["", "## Ausgeschlossen"] + [f"- `{c}`: {g}" for c, g in sorted(ausgeschlossen.items())]
    if fehler:
        md += ["", f"## Fehler ({len(fehler)}) – es wird nichts geschrieben"] + \
              [f"- `{c}`: {t}" for c, t in sorted(fehler.items())]
    if not je_code:
        md += ["", "**Kein Code erfolgreich geprüft. Das ist ein Befund, kein Erfolg.**"]
    (out / "zusammenfassung.md").write_text("\n".join(md) + "\n", encoding="utf-8")


# ─── Hauptlauf ────────────────────────────────────────────────────────────────

def main():
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                        stream=sys.stdout)   # stdout, damit `| tee` das Log mitschreibt
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--trocken", action="store_true", help="nichts schreiben (liest als ci_agent_readonly)")
    ap.add_argument("--rohdaten", metavar="DATUM", help="gespeicherte Rohdaten data/raw/wb/DATUM nutzen")
    ap.add_argument("--limit", type=int, default=0, help="nur die ersten N Codes (nur mit --trocken)")
    args = ap.parse_args()

    if not args.trocken and not args.rohdaten:
        sys.exit("Schreiben nur aus gespeicherten, vorher trocken geprüften Rohdaten: --rohdaten DATUM angeben.")
    if args.limit and not args.trocken:
        sys.exit("--limit nur mit --trocken (sonst würde nur ein Teil geschrieben).")

    datum = args.rohdaten or dt.date.today().isoformat()
    ordner = RAW_DIR / datum
    bericht_ordner = REPORT_DIR / f"{datum}_wb_trocken"
    if args.rohdaten and not ordner.is_dir():
        sys.exit(f"Rohdaten-Ordner fehlt: {ordner.relative_to(REPO_ROOT)}")
    if not args.trocken and not (bericht_ordner / "zusammenfassung.md").exists():
        sys.exit(f"Kein Trockenlauf-Bericht für {datum} ({bericht_ordner.relative_to(REPO_ROOT)}). Erst --trocken.")
    ordner.mkdir(parents=True, exist_ok=True)
    bis = int(datum[:4])

    conn = verbinde(schreiben=not args.trocken)
    cur = conn.cursor()
    source_id, codes, ausgeschlossen = lade_codes(cur)
    if args.limit:
        codes = codes[:args.limit]
    z = Zuordnung.aus_db(cur, quelle="WB", art="iso3")
    cur.execute("SELECT iso_numeric, iso_code_3 FROM countries")
    iso3_von = dict(cur.fetchall())

    log.info(f"=== WB {'TROCKEN' if args.trocken else 'SCHREIBEN'} · source_id {source_id} · "
             f"{len(codes)} Codes · {JAHR_VON}–{bis} · Rohdaten {ordner.relative_to(REPO_ROOT)} ===")
    for c, g in sorted(ausgeschlossen.items()):
        log.info(f"  ausgeschlossen: {c} ({g})")

    offline = bool(args.rohdaten)
    try:
        aggregate = aggregat_ids(lade_laender(ordner, offline))
    except LadeFehler as e:
        sys.exit(f"FEHLER Länderliste: {e}")

    fertig, fehler, je_code, alle_geaendert, alle_nur_db = {}, {}, [], [], []
    agg_gesamt, kontrolle = Counter(), Counter()
    kontroll_iso = {iso for iso, i3 in iso3_von.items() if i3 in KONTROLLLAENDER}
    for n, code in enumerate(codes, 1):
        log.info(f"[{n}/{len(codes)}] {code}")
        try:
            roh = lade_code(code, ordner, offline, bis)
            neu, b, agg = parse(roh, aggregate, z)
        except (LadeFehler, LaenderFehler) as e:
            log.error(f"  FEHLER: {e}")
            fehler[code] = str(e).replace("\n", " | ")
            continue
        agg_gesamt.update(agg)
        alt = lade_alt(cur, code, source_id)
        v, geaendert, nur_db = vergleiche(alt, neu)
        for (iso, jahr), (w, s) in neu.items():
            if iso in kontroll_iso:
                k = ("neu" if (iso, jahr) not in alt else
                     "geaendert" if not gleich(alt[(iso, jahr)][0], w) else "gleich")
                kontrolle[(iso3_von[iso], k)] += 1
        fertig[code] = neu
        alle_geaendert += [(code, k, a, w) for k, a, w in geaendert]
        alle_nur_db += [(code, k) for k in nur_db]
        je_code.append({"indicator_code": code, "api_source": roh["api_source"],
                        "lastupdated": roh["seiten"][0][0].get("lastupdated", ""),
                        **{k: b.get(k, 0) for k in ("zeilen", "laender", "von", "bis", "ohne_wert",
                                                    "null_als_fehlt", "werte_null", "aggregat_zeilen", "laut_liste_verworfen")},
                        **{k: v.get(k, 0) for k in ("db_vorher", "neu", "wert_geaendert",
                                                    "nur_status_geaendert", "gleich", "nur_in_db")}})
        log.info(f"  {b['zeilen']:,} Werte · {b['laender']} Länder · {b['von']}–{b['bis']} · "
                 f"Nullwerte {b.get('werte_null', 0)} · Null als fehlt {b.get('null_als_fehlt', 0)} · Vergleich {dict(v)}")
    try:
        z.pruefe_eindeutig()
    except LaenderFehler as e:
        fehler["(Länder eins zu eins)"] = str(e).replace("\n", " | ")
    log.info(z.bericht_text())

    if args.trocken:
        schreibe_bericht(bericht_ordner, datum, je_code, alle_geaendert, alle_nur_db, fehler, ausgeschlossen,
                         agg_gesamt, z.bericht_text(), kontrolle, iso3_von, args.limit)
        log.info(f"Bericht: {bericht_ordner.relative_to(REPO_ROOT)}/zusammenfassung.md")

    if fehler:
        log.error(f"=== {len(fehler)} von {len(codes)} Codes fehlerhaft. Es wird NICHTS geschrieben. ===")
        conn.rollback()
        conn.close()
        sys.exit(1)
    if args.trocken:
        log.info("=== Trocken: alle Codes geprüft, nichts geschrieben. ===")
        conn.rollback()
        conn.close()
        return

    from psycopg2.extras import execute_values
    eingefuegt = geaendert_n = 0
    for code, neu in fertig.items():
        rows = [(iso, code, source_id, jahr, w, s) for (iso, jahr), (w, s) in neu.items()]
        res = execute_values(cur, """
            INSERT INTO indicators (iso_numeric, indicator_code, source_id, time_period, value, obs_status)
            VALUES %s
            ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO UPDATE
            SET value = EXCLUDED.value, obs_status = EXCLUDED.obs_status, last_updated = CURRENT_TIMESTAMP
            WHERE indicators.value IS DISTINCT FROM EXCLUDED.value
               OR indicators.obs_status IS DISTINCT FROM EXCLUDED.obs_status
            RETURNING (xmax = 0)
        """, rows, page_size=2000, fetch=True)
        neu_n = sum(1 for x in res if x[0])
        eingefuegt += neu_n
        geaendert_n += len(res) - neu_n
    lastupdated = max((e["lastupdated"] for e in je_code), default="")
    cur.execute("UPDATE sources SET loaded_at = %s, loaded_version = %s WHERE id = %s",
                (dt.date.today(), f"API-Abruf {datum}, lastupdated {lastupdated}"[:50], source_id))
    cur.execute("REFRESH MATERIALIZED VIEW indicator_coverage")
    conn.commit()
    conn.close()
    log.info(f"=== Geschrieben: {eingefuegt:,} neu, {geaendert_n:,} geändert (unveränderte nicht berührt). "
             f"sources.loaded_at gesetzt, indicator_coverage aufgefrischt. ===")


if __name__ == "__main__":
    main()
