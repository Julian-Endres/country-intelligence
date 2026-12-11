"""
Comtrade-Abholer (ENTWURF 03.12.2026, noch nicht freigegeben)
==============================================================
Holt Comtrade-Daten nach einer Auftragsliste und legt die Antworten **nur als Rohdaten** ab
(P1). Er schreibt nichts in die DB; das Laden ist ein eigener Schritt. Gedacht für den
täglichen Lauf auf dem Heimserver (systemd-Timer), fortsetzbar über eine State-Datei.

Auftragsliste: src/ci/loader/comtrade_auftraege.csv (eine Zeile je Teil, Reihenfolge = prio).
Rohdaten:      data/raw/comtrade_api/<abrufdatum>/<teil>/<schlüssel>.json.gz
State:         data/state/comtrade_abholer.json
Log:           logs/comtrade_abholer.log (eine Zusammenfassung je Lauf, auch als JSON-Zeile)

Grundsätze:
- Ein Abruf gilt nur nach HTTP 200 mit gültigem JSON als erledigt; Fehler bleiben offen (P2, P3).
- Leere Antwort = eigener Status "leer" (Land hat noch nicht gemeldet), wird nach LEER_WIEDER_TAGE
  erneut versucht. Nie still verworfen (Grundsatz 7).
- Antwort mit >= max_records Zeilen gilt als abgeschnitten und wird geteilt:
  erst Perioden, dann Melder, dann Flüsse, dann Partner (P8-Gedanke: nichts halb übernehmen).
- Tageskontingent: DAILY_LIMIT echte Calls je UTC-Tag; danach Ende mit Zusammenfassung.
- Der API-Schlüssel steht nur im Header, nie im Log und nie in den Rohdaten.
- Für den späteren Loader (Entscheidung 05.12.): nur Abrufe mit Status "ok" laden, nie "geteilt"
  (abgeschnittene Datei, Teilmenge; die Daten stehen vollständig in den Teilabrufen).
- Große Melder stehen mit perioden_je_call=1 in einer eigenen Zeile unter demselben Teilnamen, damit
  die Schlüssel die schon geholten Einzelmonats-Teilabrufe treffen (Entscheidung 05.12.).

Aufruf (im venv, Repo-Wurzel):
    python3 -m ci.loader.comtrade_abholer --plan                  # nur zählen, kein Netz für Daten
    python3 -m ci.loader.comtrade_abholer --teil 1_monat_bilateral --max-calls 5   # Pilot
    python3 -m ci.loader.comtrade_abholer                         # Tageslauf bis Kontingent
    python3 -m ci.loader.comtrade_abholer --verfuegbarkeit DEU 2025   # getDa-Antwort ablegen (Felder lernen)

Belegte API-Pfade (Paket comtradeapicall, Quelltext gelesen 03.12.2026):
    /data/v1/get/{typeCode}/{freqCode}/{clCode}     Daten
    /data/v1/getDa/{typeCode}/{freqCode}/{clCode}   Verfügbarkeit (Parameter reportercode, period)
Nicht belegt, im Pilot prüfen: Flüsse RX/RM, breakdownMode=plus, Obergrenze je Call
(Leitfaden 30.11.: 100.000; Paket-README: 250.000), Perioden je Call.
"""

import argparse
import csv
import datetime as dt
import gzip
import hashlib
import json
import logging
import os
import sys
import time
from dataclasses import dataclass, field, replace
from pathlib import Path

import requests

from ci.gemeinsam.pfade import REPO_ROOT, ROHDATEN

log = logging.getLogger("comtrade_abholer")

API_HOST = "https://comtradeapi.un.org"
AUFTRAEGE_CSV = Path(__file__).resolve().parent / "comtrade_auftraege.csv"
REF_DIR = ROHDATEN / "comtrade" / "referenzlisten"
ROH_DIR = ROHDATEN / "comtrade_api"
STATE_FILE = REPO_ROOT / "data" / "state" / "comtrade_abholer.json"
LOG_FILE = REPO_ROOT / "logs" / "comtrade_abholer.log"

DAILY_LIMIT = 490
MAX_RECORDS = 100000
SLEEP = 2
VERFUEGBAR_WIEDER_TAGE = 3     # Verfügbarkeitsliste (getDa) nach so vielen Tagen neu holen
LEER_WIEDER_TAGE = 7          # leere Antworten nach so vielen Tagen erneut versuchen
FRISCH_MONATE = 3             # Monatsaufträge der letzten N Monate ...
FRISCH_WIEDER_TAGE = 14       # ... nach so vielen Tagen erneut holen (Nachmeldungen, Revisionen)


class KontingentErschoepft(Exception):
    pass


class LaufGrenze(Exception):
    """--max-calls erreicht; zählt jeden Request, auch Teilabrufe und Wiederholungen."""
    pass


# ─── Auftragsliste ───────────────────────────────────────────────────────────

@dataclass(frozen=True)
class Abruf:
    teil: str
    prio: int
    freq: str
    cl: str
    cmd: tuple
    melder: tuple          # Comtrade-Codes
    partner: tuple         # () = alle Partner, (0,) = Welt
    flows: tuple
    breakdown: str
    perioden: tuple

    def schluessel(self):
        teile = [self.teil, self.freq, self.cl, ",".join(self.cmd), ",".join(map(str, self.melder)),
                 ",".join(map(str, self.partner)) or "ALLE", ",".join(self.flows), self.breakdown,
                 ",".join(self.perioden)]
        return "|".join(teile)

    def datei_id(self):
        return hashlib.sha1(self.schluessel().encode()).hexdigest()[:16]

    def params(self, max_records):
        p = {"reporterCode": ",".join(map(str, self.melder)),
             "period": ",".join(self.perioden),
             "cmdCode": ",".join(self.cmd),
             "flowCode": ",".join(self.flows),
             "maxRecords": max_records,
             "format": "JSON",
             "includeDesc": "False",
             "breakdownMode": self.breakdown}
        if self.partner:
            p["partnerCode"] = ",".join(map(str, self.partner))
        if self.breakdown == "classic":
            # nur Gesamtwerte, wie im HS4-Loader (comtrade.py)
            p.update({"partner2Code": 0, "customsCode": "C00", "motCode": 0})
        return p


def perioden_liste(freq, von, bis, heute):
    """Perioden als Text: Jahre 'JJJJ' oder Monate 'JJJJMM'. 'heute' = aktueller Monat/aktuelles Jahr."""
    if freq == "A":
        ende = heute.year if bis == "heute" else int(bis)
        return [str(j) for j in range(int(von), ende + 1)]
    if freq == "M":
        j, m = (int(x) for x in von.split("-"))
        ej, em = (heute.year, heute.month) if bis == "heute" else (int(x) for x in bis.split("-"))
        out = []
        while (j, m) <= (ej, em):
            out.append(f"{j}{m:02d}")
            j, m = (j + 1, 1) if m == 12 else (j, m + 1)
        return out
    raise ValueError(f"Unbekannte Frequenz {freq!r}")


def chunks(lst, n):
    return [lst[i:i + n] for i in range(0, len(lst), n)]


def lade_melder(pfad=REF_DIR / "Reporters.json"):
    """ISO3 -> [(code, von_jahr, bis_jahr)] aus der lokalen Comtrade-Melderliste. Gruppen ausgelassen."""
    if not pfad.is_file():
        raise SystemExit(f"Melderliste fehlt: {pfad} (wird vom HS4-Loader comtrade.py geholt)")
    daten = json.loads(pfad.read_text(encoding="utf-8"))
    eintraege = daten.get("results", daten) if isinstance(daten, dict) else daten
    melder = {}
    for e in eintraege:
        if e.get("isGroup"):
            continue
        iso3, code = e.get("reporterCodeIsoAlpha3"), e.get("reporterCode")
        if not iso3 or code is None:
            log.warning(f"Melder ohne ISO3 oder Code übersprungen: {e}")
            continue
        von = int(str(e.get("entryEffectiveDate") or "1900")[:4])
        bis = int(str(e.get("entryExpiredDate") or "9999")[:4])
        melder.setdefault(iso3, []).append((int(code), von, bis))
    if not melder:
        raise SystemExit("Melderliste leer oder Feldnamen geändert – Abbruch.")
    return melder


def code_fuer(melder, iso3, jahr):
    """Gültiger Comtrade-Code für ein Land in einem Jahr; unbekannt -> Abbruch (P9)."""
    if iso3 not in melder:
        raise SystemExit(f"Unbekanntes Land in der Auftragsliste: {iso3}")
    treffer = [c for c, von, bis in melder[iso3] if von <= jahr <= bis]
    if len(treffer) != 1:
        raise SystemExit(f"{iso3} {jahr}: {len(treffer)} gültige Comtrade-Codes {treffer} – Zuordnung prüfen")
    return treffer[0]


def lese_auftraege(pfad=AUFTRAEGE_CSV):
    with open(pfad, newline="", encoding="utf-8") as f:
        zeilen = list(csv.DictReader(f))
    if not zeilen:
        raise SystemExit(f"Auftragsliste leer: {pfad}")
    return sorted(zeilen, key=lambda z: int(z["prio"]))


def erzeuge_abrufe(zeile, melder, heute, verfuegbar=None):
    """Eine Zeile der Auftragsliste -> Liste von Abrufen, neueste Perioden zuerst.
    verfuegbar: Menge (comtrade_code, periode) laut getDa. Dann nur Melder und Perioden, die
    Comtrade schon veröffentlicht hat (spart Calls für noch nicht gemeldete Monate)."""
    perioden = perioden_liste(zeile["freq"], zeile["von"], zeile["bis"], heute)
    perioden.reverse()  # aktuelle Entwicklungen zuerst
    pblocks = chunks(perioden, int(zeile["perioden_je_call"]))
    cmd = tuple(zeile["cmd"].split(";"))
    flows = tuple(zeile["flows"].split(","))
    partner = () if zeile["partner"] == "ALLE" else tuple(int(p) for p in zeile["partner"].split(";"))
    abrufe = []
    for pb in pblocks:
        jahr = int(pb[0][:4])
        if zeile["melder"] == "ALLE":
            # ohne_melder: Länder, die eine andere Zeile schon holt (sonst doppelte Calls unter anderem Schlüssel)
            ohne = set(filter(None, (zeile.get("ohne_melder") or "").split(";")))
            unbekannt = ohne - set(melder)
            if unbekannt:
                raise SystemExit(f"Unbekanntes Land in ohne_melder: {sorted(unbekannt)}")
            codes = sorted({code_fuer(melder, iso, jahr) for iso in melder
                            if iso not in ohne and any(von <= jahr <= bis for _, von, bis in melder[iso])})
        else:
            codes = [code_fuer(melder, iso, jahr) for iso in zeile["melder"].split(";")]
        if verfuegbar is not None:
            codes = [c for c in codes if any((c, p) in verfuegbar for p in pb)]
            pb = [p for p in pb if any((c, p) in verfuegbar for c in codes)]
            if not codes:
                continue
        for mb in chunks(codes, int(zeile["melder_je_call"])):
            abrufe.append(Abruf(zeile["teil"], int(zeile["prio"]), zeile["freq"], zeile["cl"], cmd,
                                tuple(mb), partner, flows, zeile["breakdown"], tuple(pb)))
    return abrufe


# ─── State ───────────────────────────────────────────────────────────────────

def lade_state(pfad=STATE_FILE):
    if pfad.is_file():
        return json.loads(pfad.read_text(encoding="utf-8"))
    return {"tag": None, "calls_heute": 0, "calls_gesamt": 0, "abrufe": {}}


def speichere_state(state, pfad=STATE_FILE):
    pfad.parent.mkdir(parents=True, exist_ok=True)
    tmp = pfad.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, indent=1, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, pfad)


def faellig(abruf, state, heute, alle_partner=()):
    """Muss dieser Abruf (noch einmal) laufen? Ein geteilter Abruf ist fällig, solange ein Teil fällig ist."""
    e = state["abrufe"].get(abruf.schluessel())
    if e is None or e["status"] == "fehler":
        return True
    if e["status"] == "geteilt":
        return any(faellig(t, state, heute, alle_partner) for t in teile(abruf, alle_partner))
    alter = (heute - dt.date.fromisoformat(e["abgerufen"][:10])).days
    if e["status"] == "leer":
        return alter >= LEER_WIEDER_TAGE
    if abruf.freq == "M":
        neueste = abruf.perioden[0]
        grenze = heute.year * 12 + heute.month - FRISCH_MONATE
        if int(neueste[:4]) * 12 + int(neueste[4:]) >= grenze:
            return alter >= FRISCH_WIEDER_TAGE
    return False


# ─── API ─────────────────────────────────────────────────────────────────────

class Client:
    def __init__(self, key, state, state_pfad=STATE_FILE, limit=DAILY_LIMIT, sleep=SLEEP, session=None,
                 lauf_limit=None):
        if not key:
            raise SystemExit("COMTRADE_KEY fehlt in der Umgebung (.env) – Abbruch.")
        self.key, self.state, self.state_pfad = key, state, state_pfad
        self.limit, self.sleep = limit, sleep
        self.lauf_limit, self.lauf_calls = lauf_limit, 0
        self.http = session or requests.Session()

    def _zaehle(self, heute_utc):
        if self.state["tag"] != heute_utc:
            self.state["tag"], self.state["calls_heute"] = heute_utc, 0
        if self.state["calls_heute"] >= self.limit:
            raise KontingentErschoepft()
        if self.lauf_limit is not None and self.lauf_calls >= self.lauf_limit:
            raise LaufGrenze()
        self.lauf_calls += 1
        self.state["calls_heute"] += 1
        self.state["calls_gesamt"] += 1
        speichere_state(self.state, self.state_pfad)

    def get(self, pfad, params, versuche=3):
        """HTTP 200 mit JSON -> (status, body). Sonst Exception. Nie still leer."""
        url = API_HOST + pfad
        letzter = None
        for v in range(1, versuche + 1):
            self._zaehle(dt.datetime.now(dt.timezone.utc).date().isoformat())
            try:
                r = self.http.get(url, params=params, timeout=180,
                                  headers={"Ocp-Apim-Subscription-Key": self.key,
                                           "User-Agent": "country-intelligence-abholer"})
            except requests.RequestException as e:
                letzter = f"Verbindung: {type(e).__name__}"
                time.sleep(30 * v)
                continue
            finally:
                time.sleep(self.sleep)
            if r.status_code == 200:
                if not r.content:
                    raise RuntimeError("HTTP 200 mit leerem Körper (P2)")
                body = r.json()
                if isinstance(body, dict) and body.get("error"):
                    raise RuntimeError(f"API-Fehler: {str(body['error'])[:300]}")
                return r.status_code, body
            text = r.text[:300]
            if r.status_code in (403, 429) and "quota" in text.lower():
                raise KontingentErschoepft()
            if r.status_code in (400, 401, 404):
                raise RuntimeError(f"HTTP {r.status_code}: {text}")  # nie wiederholen (4xx)
            letzter = f"HTTP {r.status_code}: {text}"
            time.sleep(60 if r.status_code == 429 else 10 * v)
        raise RuntimeError(f"Nach {versuche} Versuchen gescheitert: {letzter}")


# ─── Ablage ──────────────────────────────────────────────────────────────────

def lege_ab(abruf, params, status, body, abgerufen, roh_dir=ROH_DIR):
    """Antwort roh speichern (ohne Schlüssel). Gibt (pfad relativ zum Repo, sha256, zeilen) zurück."""
    zeilen = len(body.get("data") or []) if isinstance(body, dict) else 0
    ziel = roh_dir / abgerufen[:10] / abruf.teil / f"{abruf.datei_id()}.json.gz"
    ziel.parent.mkdir(parents=True, exist_ok=True)
    inhalt = {"meta": {"schluessel": abruf.schluessel(), "params": params, "http_status": status,
                       "abgerufen_utc": abgerufen, "zeilen": zeilen,
                       "count_laut_api": body.get("count") if isinstance(body, dict) else None},
              "body": body}
    with gzip.open(ziel, "wt", encoding="utf-8") as f:
        json.dump(inhalt, f, ensure_ascii=False)
    sha = hashlib.sha256(ziel.read_bytes()).hexdigest()
    try:
        rel = str(ziel.relative_to(REPO_ROOT))
    except ValueError:
        rel = str(ziel)
    return rel, sha, zeilen


# ─── Teilen ──────────────────────────────────────────────────────────────────

def teile(abruf, alle_partner):
    """Abgeschnittenen Abruf halbieren: Perioden, Melder, Flüsse, dann Partner."""
    def halb(t):
        m = len(t) // 2
        return t[:m], t[m:]
    if len(abruf.perioden) > 1:
        a, b = halb(abruf.perioden)
        return [replace(abruf, perioden=a), replace(abruf, perioden=b)]
    if len(abruf.melder) > 1:
        a, b = halb(abruf.melder)
        return [replace(abruf, melder=a), replace(abruf, melder=b)]
    if len(abruf.flows) > 1:
        return [replace(abruf, flows=(f,)) for f in abruf.flows]
    partner = abruf.partner or tuple(alle_partner)
    if len(partner) > 1:
        a, b = halb(partner)
        return [replace(abruf, partner=a), replace(abruf, partner=b)]
    raise RuntimeError(f"Nicht weiter teilbar und trotzdem abgeschnitten: {abruf.schluessel()}")


def lade_partner(pfad=REF_DIR / "partnerAreas.json"):
    """Alle Partnercodes ohne Gruppen und ohne Welt, für das Teilen nach Partnern."""
    daten = json.loads(pfad.read_text(encoding="utf-8"))
    eintraege = daten.get("results", daten) if isinstance(daten, dict) else daten
    codes = sorted({int(e["PartnerCode"]) for e in eintraege
                    if e.get("PartnerCode") is not None and not e.get("isGroup") and int(e["PartnerCode"]) != 0})
    if not codes:
        raise SystemExit("Partnerliste leer oder Feldnamen geändert – Abbruch.")
    return codes


# ─── Verfügbarkeit ───────────────────────────────────────────────────────────

def verfuegbarkeit(client, state, freq, cl, perioden, heute, je_call=12):
    """Menge (comtrade_code, periode), die Comtrade veröffentlicht hat (getDa, alle Melder).
    Zwischengespeichert im State, nach VERFUEGBAR_WIEDER_TAGE neu geholt."""
    schl = f"{freq}/{cl}"
    cache = state.setdefault("verfuegbarkeit", {}).get(schl)
    if cache and (heute - dt.date.fromisoformat(cache["abgerufen"])).days < VERFUEGBAR_WIEDER_TAGE \
            and set(perioden) <= set(cache["perioden"]):
        return {(c, p) for c, p in cache["paare"]}
    paare = set()
    for block in chunks(sorted(perioden), je_call):
        _, body = client.get(f"/data/v1/getDa/C/{freq}/{cl}", {"period": ",".join(block)})
        for z in body.get("data") or []:
            if "reporterCode" not in z or "period" not in z:
                raise SystemExit(f"getDa-Antwort ohne reporterCode/period, Felder: {sorted(z)}")
            paare.add((int(z["reporterCode"]), str(z["period"])))
    log.info(f"Verfügbarkeit {schl}: {len(paare)} Melder-Perioden für {len(perioden)} Perioden")
    state["verfuegbarkeit"][schl] = {"abgerufen": heute.isoformat(), "perioden": sorted(perioden),
                                     "paare": sorted([list(x) for x in paare])}
    return paare


# ─── Lauf ────────────────────────────────────────────────────────────────────

def hole(abruf, client, state, zaehler, max_records, alle_partner, heute, roh_dir=ROH_DIR):
    """Einen Abruf holen, bei Grenze teilen (rekursiv). Fehler bleiben im State offen.
    War der Abruf schon geteilt, werden nur die fälligen Teile geholt (kein erneuter Gesamt-Call)."""
    schl = abruf.schluessel()
    if state["abrufe"].get(schl, {}).get("status") == "geteilt":
        for t in teile(abruf, alle_partner):
            if faellig(t, state, heute, alle_partner):
                hole(t, client, state, zaehler, max_records, alle_partner, heute, roh_dir)
        return
    params = abruf.params(max_records)
    pfad = f"/data/v1/get/C/{abruf.freq}/{abruf.cl}"
    abgerufen = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
    try:
        status, body = client.get(pfad, params)
    except (KontingentErschoepft, LaufGrenze):
        raise
    except Exception as e:  # Fehler wird gemeldet und bleibt offen, kein stilles Weiter
        state["abrufe"][schl] = {"status": "fehler", "abgerufen": abgerufen, "fehler": str(e)[:300]}
        zaehler["fehler"] += 1
        log.error(f"FEHLER {abruf.teil} {abruf.melder} {abruf.perioden}: {e}")
        return
    rel, sha, n = lege_ab(abruf, params, status, body, abgerufen, roh_dir)
    if n >= max_records:
        log.warning(f"  {n} Zeilen = Grenze, teile {abruf.teil} {abruf.melder} {abruf.perioden}")
        state["abrufe"][schl] = {"status": "geteilt", "abgerufen": abgerufen, "datei": rel, "sha256": sha}
        zaehler["geteilt"] += 1
        for teilabruf in teile(abruf, alle_partner):
            hole(teilabruf, client, state, zaehler, max_records, alle_partner, heute, roh_dir)
        return
    st = "leer" if n == 0 else "ok"
    state["abrufe"][schl] = {"status": st, "abgerufen": abgerufen, "datei": rel, "sha256": sha, "zeilen": n}
    zaehler[st] += 1
    zaehler["zeilen"] += n
    if st == "leer":
        log.info(f"  leer: {abruf.teil} Melder {abruf.melder} Perioden {abruf.perioden}")


def main(argv=None):
    ap = argparse.ArgumentParser(description="Comtrade-Abholer: holt nach Auftragsliste, legt Rohdaten ab.")
    ap.add_argument("--plan", action="store_true", help="nur zählen, was fällig ist; holt keine Daten")
    ap.add_argument("--teil", help="nur diesen Teil (Spalte teil der Auftragsliste)")
    ap.add_argument("--max-calls", type=int, help="höchstens so viele Abrufe (Pilot)")
    ap.add_argument("--max-records", type=int, default=MAX_RECORDS)
    ap.add_argument("--ohne-verfuegbarkeit", action="store_true",
                    help="getDa nicht nutzen (alle Melder und Perioden abfragen, auch noch nicht gemeldete)")
    ap.add_argument("--verfuegbarkeit", nargs=2, metavar=("ISO3", "PERIODE"),
                    help="getDa-Antwort für ein Land und eine Periode ablegen (Felder kennenlernen)")
    a = ap.parse_args(argv)

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                        handlers=[logging.StreamHandler(), logging.FileHandler(LOG_FILE, encoding="utf-8")])

    heute = dt.date.today()
    melder = lade_melder()
    state = lade_state()

    if a.verfuegbarkeit:
        from dotenv import load_dotenv
        load_dotenv(REPO_ROOT / ".env")
        iso3, periode = a.verfuegbarkeit
        client = Client(os.getenv("COMTRADE_KEY"), state)
        freq = "M" if len(periode) == 6 else "A"
        params = {"reportercode": code_fuer(melder, iso3, int(periode[:4])), "period": periode}
        status, body = client.get(f"/data/v1/getDa/C/{freq}/HS", params)
        ab = Abruf("verfuegbarkeit", 0, freq, "HS", ("getDa",), (params["reportercode"],), (), (), "-", (periode,))
        rel, _, n = lege_ab(ab, params, status, body, dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"))
        print(f"{n} Einträge, abgelegt: {rel}")
        if n:
            print("Felder:", sorted(body["data"][0].keys()))
        return 0

    alle_partner = lade_partner()
    client = None
    if not a.plan:
        from dotenv import load_dotenv
        load_dotenv(REPO_ROOT / ".env")
        client = Client(os.getenv("COMTRADE_KEY"), state, lauf_limit=a.max_calls)
    faellige = []
    try:
        for zeile in lese_auftraege():
            if a.teil and zeile["teil"] != a.teil:
                continue
            verf = None
            if not a.ohne_verfuegbarkeit:
                perioden = perioden_liste(zeile["freq"], zeile["von"], zeile["bis"], heute)
                if client is not None:
                    verf = verfuegbarkeit(client, state, zeile["freq"], zeile["cl"], perioden, heute)
                else:  # --plan: nur zwischengespeicherte Verfügbarkeit, kein Netz
                    c = state.get("verfuegbarkeit", {}).get(f"{zeile['freq']}/{zeile['cl']}")
                    verf = {(x, p) for x, p in c["paare"]} if c else None
            faellige += [ab for ab in erzeuge_abrufe(zeile, melder, heute, verf)
                         if faellig(ab, state, heute, alle_partner)]
    except (KontingentErschoepft, LaufGrenze):
        speichere_state(state)
        log.info("ZUSAMMENFASSUNG " + json.dumps({"ende": "Grenze schon bei der Verfügbarkeitsabfrage"}))
        return 0
    speichere_state(state)
    if a.teil and not faellige and a.teil not in {z["teil"] for z in lese_auftraege()}:
        raise SystemExit(f"Teil {a.teil!r} steht nicht in der Auftragsliste")

    je_teil = {}
    for ab in faellige:
        je_teil[ab.teil] = je_teil.get(ab.teil, 0) + 1
    log.info(f"Fällige Abrufe: {len(faellige)} {je_teil}")
    if a.plan:
        print(json.dumps({"faellig": len(faellige), "je_teil": je_teil}, ensure_ascii=False))
        return 0

    zaehler = {"ok": 0, "leer": 0, "geteilt": 0, "fehler": 0, "zeilen": 0}
    calls_vorher = state["calls_gesamt"] - client.lauf_calls  # inkl. Verfügbarkeitsabfragen
    grund = "alle fälligen Abrufe erledigt"
    try:
        for i, ab in enumerate(faellige, 1):
            log.info(f"[{i}/{len(faellige)}] {ab.teil} Melder {ab.melder} Perioden {ab.perioden}")
            hole(ab, client, state, zaehler, a.max_records, alle_partner, heute)
            speichere_state(state)
    except KontingentErschoepft:
        grund = "Tageskontingent erschöpft, morgen weiter"
    except LaufGrenze:
        grund = f"--max-calls {a.max_calls} erreicht"
    finally:
        speichere_state(state)
    offen = sum(1 for ab in faellige if faellig(ab, state, heute, alle_partner))
    bericht = {"lauf": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "ende": grund,
               "calls": state["calls_gesamt"] - calls_vorher, **zaehler, "offen": offen}
    log.info("ZUSAMMENFASSUNG " + json.dumps(bericht, ensure_ascii=False))
    return 1 if zaehler["fehler"] else 0


if __name__ == "__main__":
    sys.exit(main())
