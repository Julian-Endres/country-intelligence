"""
OpenAlex-Abholer (ENTWURF 12.12.2026, noch nicht freigegeben)
=============================================================
Holt Zählungen aus der OpenAlex-API (Publikationen je Land, Jahr, Fachgebiet, Ko-Autorschaft) nach
einer Auftragsliste und legt die Antworten **nur als Rohdaten** ab (P1). Schreibt nichts in die DB;
das Laden ist ein eigener Schritt mit der nächsten DB-Version (Julian, 12.12.). Gedacht für den
täglichen Lauf auf dem Heimserver (systemd-Timer), fortsetzbar über eine State-Datei. Muster:
Comtrade-Abholer.

Auftragsliste: src/ci/loader/openalex_auftraege.csv (eine Zeile je Teil, Reihenfolge = Priorität)
Rohdaten:      data/raw/openalex/<abrufdatum>/<teil>/<schlüssel>.json.gz (alle Seiten eines Abrufs in einer Datei)
State:         data/state/openalex_abholer.json
Log:           logs/openalex_abholer.log (eine ZUSAMMENFASSUNG je Lauf als JSON-Zeile)

Ebenen der Auftragsliste:
  jahr       ein Abruf je Jahr; filter enthält {jahr}
  land_jahr  ein Abruf je Land und Jahr; filter enthält {jahr} und {land}. Die Länder kommen aus der
             Antwort des Teils in quelle_teil für dasselbe Jahr (Codes der Quelle, keine eigene Liste,
             keine Zuordnung hier; die macht erst der Loader über das Länder-Modul, P9).

Grundsätze:
- Ein Abruf gilt nur nach HTTP 200 mit gültigem JSON und allen Seiten als erledigt (P2, P3).
- meta.count = 0 ist ein eigener Status "leer", nie still verworfen; eine Seite ohne group_by-Liste
  ist ein Fehler.
- Gruppen über 200 werden mit cursor=* geblättert, bis next_cursor leer ist (Hilfe OpenAlex, Grouping).
- Tageslimit DAILY_LIMIT echte Calls je UTC-Tag (frei: 1 $ am Tag, group_by 0,10 $ je 1.000 Calls,
  Preisliste gelesen 12.12.). HTTP 429 = Kontingent erschöpft, morgen weiter.
- Der Schlüssel (OPENALEX_KEY aus .env) geht nur als Parameter api_key in die Anfrage. Er steht nie
  in Log, State oder Rohdaten; Fehlertexte werden vorher bereinigt.
- 4xx nie wiederholen (ein unbekanntes Filterfeld meldet die API mit 400 = laut).
- Jeder Abrufordner ist ein Stand der Quelle. OpenAlex ändert sich laufend; der Loader liest später
  genau einen Abrufstand je Teil, Stände werden nicht gemischt.

Belegt (Hilfeseiten OpenAlex, gelesen 12.12.): api_key als Parameter, 429 bei Limit, group_by mit
meta.count, meta.groups_count, meta.next_cursor, bis 200 Gruppen je Seite, :include_unknown,
group_by=authorships.countries. Pilot 12.12.: Länder-Schlüssel https://openalex.org/countries/XX, unbekannt
= .../countries/UNKNOWN. Gegenprobe 12.12.: Filter authorships.countries:ad für 1990 ergibt meta.count 2,
gleich dem Wert für Andorra aus Teil 1 (Welt 1990: 2.014.416), der Filter wirkt. group_by primary_topic.field.id
antwortet ohne Fehler.

Aufruf (im venv, Repo-Wurzel):
    python3 -m ci.loader.openalex_abholer --plan                 # nur zählen, was fällig ist; kein Netz
    python3 -m ci.loader.openalex_abholer --teil 1_land_jahr --max-calls 3   # Pilot
    python3 -m ci.loader.openalex_abholer                        # Tageslauf bis Kontingent
"""

import argparse
import csv
import datetime as dt
import gzip
import hashlib
import json
import logging
import os
import re
import sys
import time
from dataclasses import dataclass
from pathlib import Path

import requests

from ci.gemeinsam.pfade import REPO_ROOT, ROHDATEN

log = logging.getLogger("openalex_abholer")

API = "https://api.openalex.org/works"
AUFTRAEGE_CSV = Path(__file__).resolve().parent / "openalex_auftraege.csv"
ROH_DIR = ROHDATEN / "openalex"
STATE_FILE = REPO_ROOT / "data" / "state" / "openalex_abholer.json"
LOG_FILE = REPO_ROOT / "logs" / "openalex_abholer.log"
USER_AGENT = "country-intelligence-abholer/0.1 (+https://github.com/Julian-Endres/country-intelligence)"

DAILY_LIMIT = 8000
PER_PAGE = 200
MAX_SEITEN = 20          # mehr Seiten je Abruf = Fehler (Schutz gegen Endlosschleife)
SLEEP = 0.2
EBENEN = {"jahr", "land_jahr"}
SPALTEN = ["teil", "ebene", "filter", "group_by", "quelle_teil", "von", "bis", "rhythmus_tage", "beschreibung"]


class KontingentErschoepft(Exception):
    pass


class LaufGrenze(Exception):
    pass


class AbrufFehler(Exception):
    """Fehler eines Abrufs: wird gemeldet, die übrigen Abrufe laufen weiter."""


@dataclass(frozen=True)
class Abruf:
    teil: str
    jahr: int
    land: str = ""
    filter: str = ""
    group_by: str = ""

    def schluessel(self):
        return f"{self.teil}|{self.jahr}|{self.land}"

    def datei_id(self):
        return f"{self.jahr}_{self.land}" if self.land else str(self.jahr)


# ─── Auftragsliste und State ─────────────────────────────────────────────────

def lese_auftraege(pfad=AUFTRAEGE_CSV):
    with open(pfad, newline="", encoding="utf-8") as f:
        r = csv.DictReader(f)
        if r.fieldnames != SPALTEN:
            raise SystemExit(f"{pfad.name}: Spalten {r.fieldnames}, erwartet {SPALTEN}")
        zeilen = list(r)
    if not zeilen:
        raise SystemExit(f"Auftragsliste leer: {pfad}")
    teile = [z["teil"] for z in zeilen]
    if len(set(teile)) != len(teile):
        raise SystemExit(f"Teil doppelt in {pfad.name}")
    for z in zeilen:
        if not re.fullmatch(r"[a-z0-9_]+", z["teil"]):
            raise SystemExit(f"Teil {z['teil']!r}: nur a-z, 0-9, _")
        if z["ebene"] not in EBENEN:
            raise SystemExit(f"{z['teil']}: unbekannte Ebene {z['ebene']!r}")
        if "{jahr}" not in z["filter"]:
            raise SystemExit(f"{z['teil']}: filter ohne {{jahr}}")
        if z["ebene"] == "land_jahr" and ("{land}" not in z["filter"] or z["quelle_teil"] not in teile):
            raise SystemExit(f"{z['teil']}: land_jahr braucht {{land}} im filter und einen bekannten quelle_teil")
        if int(z["von"]) > int(z["bis"]) or int(z["rhythmus_tage"]) < 1:
            raise SystemExit(f"{z['teil']}: von/bis oder rhythmus_tage ungültig")
    return zeilen


def lade_state(pfad=STATE_FILE):
    if pfad.is_file():
        return json.loads(pfad.read_text(encoding="utf-8"))
    return {"tag": None, "calls_heute": 0, "calls_gesamt": 0, "abrufe": {}, "laender": {}}


def speichere_state(state, pfad=STATE_FILE):
    pfad.parent.mkdir(parents=True, exist_ok=True)
    tmp = pfad.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, indent=1, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, pfad)


def land_code(key):
    """Länder-Schlüssel der Antwort -> Code für den Filter (letzter Pfadteil, z. B. .../countries/DE -> DE).
    Unbekanntes Land (.../countries/UNKNOWN, Pilot 12.12.) -> None; es bleibt in den Rohdaten."""
    code = str(key).rstrip("/").rsplit("/", 1)[-1]
    if code.lower() == "unknown":
        return None
    if not re.fullmatch(r"[A-Za-z]{2}", code):
        raise AbrufFehler(f"Länder-Schlüssel {key!r} hat kein erwartetes Format (zwei Buchstaben)")
    return code


def erzeuge_abrufe(zeile, state):
    """Abrufe eines Teils. Gibt (abrufe, wartend) zurück; wartend = Jahre ohne Länderliste aus quelle_teil."""
    abrufe, wartend = [], []
    for jahr in range(int(zeile["von"]), int(zeile["bis"]) + 1):
        if zeile["ebene"] == "jahr":
            abrufe.append(Abruf(zeile["teil"], jahr, "", zeile["filter"].format(jahr=jahr), zeile["group_by"]))
            continue
        laender = state["laender"].get(f"{zeile['quelle_teil']}|{jahr}")
        if not laender:
            wartend.append(jahr)
            continue
        for land in laender:
            abrufe.append(Abruf(zeile["teil"], jahr, land, zeile["filter"].format(jahr=jahr, land=land.lower()),
                                zeile["group_by"]))
    return abrufe, wartend


def faellig(abruf, state, heute, rhythmus_tage):
    e = state["abrufe"].get(abruf.schluessel())
    if e is None or e["status"] == "fehler":
        return True
    return (heute - dt.date.fromisoformat(e["abgerufen"][:10])).days >= rhythmus_tage


# ─── API ─────────────────────────────────────────────────────────────────────

class Client:
    def __init__(self, key, state, state_pfad=STATE_FILE, limit=DAILY_LIMIT, sleep=SLEEP, session=None,
                 lauf_limit=None):
        if not key:
            raise SystemExit("OPENALEX_KEY fehlt in der Umgebung (.env) – Abbruch.")
        self.key, self.state, self.state_pfad = key, state, state_pfad
        self.limit, self.sleep = limit, sleep
        self.lauf_limit, self.lauf_calls = lauf_limit, 0
        self.http = session or requests.Session()
        self.http.headers["User-Agent"] = USER_AGENT

    def sauber(self, text):
        return str(text).replace(self.key, "***")

    def _zaehle(self):
        heute_utc = dt.datetime.now(dt.timezone.utc).date().isoformat()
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

    def get(self, params, versuche=3):
        """HTTP 200 mit JSON -> body. Sonst Exception. Nie still leer."""
        letzter = None
        for v in range(1, versuche + 1):
            self._zaehle()
            try:
                r = self.http.get(API, params={**params, "api_key": self.key}, timeout=(30, 120))
            except requests.RequestException as e:
                letzter = self.sauber(f"Verbindung: {type(e).__name__}: {e}")[:300]
                time.sleep(30 * v)
                continue
            finally:
                time.sleep(self.sleep)
            if r.status_code == 200:
                if not r.content:
                    raise AbrufFehler("HTTP 200 mit leerem Körper (P2)")
                try:
                    return r.json()
                except ValueError as e:
                    raise AbrufFehler(f"HTTP 200 ohne gültiges JSON: {e}") from None
            text = self.sauber(r.text[:300])
            if r.status_code == 429:
                raise KontingentErschoepft()
            if 400 <= r.status_code < 500:
                raise AbrufFehler(f"HTTP {r.status_code}: {text}")  # nie wiederholen (4xx)
            letzter = f"HTTP {r.status_code}: {text}"
            time.sleep(10 * v)
        raise AbrufFehler(f"Nach {versuche} Versuchen gescheitert: {letzter}")


# ─── Abruf und Ablage ────────────────────────────────────────────────────────

def hole_alle_seiten(abruf, client):
    """Alle Seiten eines group_by-Abrufs. Gibt (seiten, gruppen, meta_count) zurück."""
    seiten, gruppen, cursor = [], [], "*"
    params = {"filter": abruf.filter, "group_by": abruf.group_by, "per_page": PER_PAGE}
    while cursor:
        if len(seiten) >= MAX_SEITEN:
            raise AbrufFehler(f"mehr als {MAX_SEITEN} Seiten – Abbruch (Endlosschleife?)")
        body = client.get({**params, "cursor": cursor})
        if not isinstance(body, dict) or "meta" not in body or not isinstance(body.get("group_by"), list):
            raise AbrufFehler(f"Antwort ohne meta oder group_by-Liste, Felder: {sorted(body) if isinstance(body, dict) else type(body)}")
        seiten.append(body)
        gruppen += body["group_by"]
        cursor = body["meta"].get("next_cursor")
        if body["meta"].get("count") == 0:
            break
        if not body["group_by"] and cursor:
            raise AbrufFehler("leere Seite mit next_cursor – Antwortform geändert?")
    return seiten, gruppen, seiten[0]["meta"].get("count")


def lege_ab(abruf, seiten, abgerufen, roh_dir=ROH_DIR):
    """Antwort roh speichern (ohne Schlüssel). Gibt (pfad relativ zum Repo, sha256) zurück."""
    ziel = roh_dir / abgerufen[:10] / abruf.teil / f"{abruf.datei_id()}.json.gz"
    if ziel.exists():  # zweiter Abruf am selben Tag (z. B. nach Fehler): nie überschreiben, Uhrzeit anhängen
        ziel = ziel.with_name(f"{abruf.datei_id()}_{abgerufen[11:19].replace(':', '')}.json.gz")
        if ziel.exists():
            raise AbrufFehler(f"{ziel} existiert schon, wird nicht überschrieben")
    ziel.parent.mkdir(parents=True, exist_ok=True)
    inhalt = {"meta": {"schluessel": abruf.schluessel(), "filter": abruf.filter, "group_by": abruf.group_by,
                       "per_page": PER_PAGE, "seiten": len(seiten), "abgerufen_utc": abgerufen,
                       "lizenz": "CC0 (OpenAlex)"},
              "seiten": seiten}
    part = ziel.with_name(ziel.name + ".part")
    with gzip.open(part, "wt", encoding="utf-8") as f:
        json.dump(inhalt, f, ensure_ascii=False)
    os.replace(part, ziel)
    sha = hashlib.sha256(ziel.read_bytes()).hexdigest()
    try:
        rel = str(ziel.relative_to(REPO_ROOT))
    except ValueError:
        rel = str(ziel)
    return rel, sha


def hole(abruf, client, state, zaehler, roh_dir=ROH_DIR):
    abgerufen = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
    try:
        seiten, gruppen, count = hole_alle_seiten(abruf, client)
        codes = None
        if abruf.group_by.split(":")[0] == "authorships.countries" and not abruf.land:
            codes = sorted({c for c in (land_code(g["key"]) for g in gruppen) if c})  # vor dem Ablegen prüfen
        rel, sha = lege_ab(abruf, seiten, abgerufen, roh_dir)
    except AbrufFehler as e:
        zaehler["fehler"] += 1
        log.error(f"FEHLER {abruf.schluessel()}: {e}")
        state["abrufe"][abruf.schluessel()] = {"status": "fehler", "abgerufen": abgerufen, "fehler": str(e)[:300]}
        return
    status = "leer" if count == 0 else "ok"
    if status == "leer":
        log.warning(f"  {abruf.schluessel()}: meta.count = 0 (leer, abgelegt)")
    zaehler[status] += 1
    zaehler["gruppen"] += len(gruppen)
    state["abrufe"][abruf.schluessel()] = {"status": status, "abgerufen": abgerufen, "datei": rel, "sha256": sha,
                                           "count": count, "gruppen": len(gruppen), "seiten": len(seiten)}
    if codes is not None:
        state["laender"][f"{abruf.teil}|{abruf.jahr}"] = codes


# ─── Lauf ────────────────────────────────────────────────────────────────────

def faellige_abrufe(zeilen, state, heute, nur_teil=None):
    faellige, wartend = [], {}
    for z in zeilen:
        if nur_teil and z["teil"] != nur_teil:
            continue
        abrufe, w = erzeuge_abrufe(z, state)
        if w:
            wartend[z["teil"]] = len(w)
        faellige += [a for a in abrufe if faellig(a, state, heute, int(z["rhythmus_tage"]))]
    return faellige, wartend


def main(argv=None):
    ap = argparse.ArgumentParser(description="OpenAlex-Abholer: holt Zählungen nach Auftragsliste, legt Rohdaten ab.")
    ap.add_argument("--plan", action="store_true", help="nur zählen, was fällig ist; kein Netz")
    ap.add_argument("--teil", help="nur diesen Teil")
    ap.add_argument("--max-calls", type=int, help="höchstens so viele Calls (Pilot)")
    a = ap.parse_args(argv)

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                        handlers=[logging.StreamHandler(), logging.FileHandler(LOG_FILE, encoding="utf-8")])

    heute = dt.date.today()
    zeilen = lese_auftraege(AUFTRAEGE_CSV)
    if a.teil and a.teil not in {z["teil"] for z in zeilen}:
        raise SystemExit(f"Teil {a.teil!r} steht nicht in der Auftragsliste")
    state = lade_state(STATE_FILE)
    faellige, wartend = faellige_abrufe(zeilen, state, heute, a.teil)
    je_teil = {}
    for ab in faellige:
        je_teil[ab.teil] = je_teil.get(ab.teil, 0) + 1
    log.info(f"Fällige Abrufe: {len(faellige)} {je_teil}; Jahre ohne Länderliste (warten auf quelle_teil): {wartend}")
    if a.plan:
        print(json.dumps({"faellig": len(faellige), "je_teil": je_teil, "wartend": wartend}, ensure_ascii=False))
        return 0

    from dotenv import load_dotenv
    load_dotenv(REPO_ROOT / ".env")
    client = Client(os.getenv("OPENALEX_KEY"), state, state_pfad=STATE_FILE, lauf_limit=a.max_calls)
    zaehler = {"ok": 0, "leer": 0, "fehler": 0, "gruppen": 0}
    grund = "alle fälligen Abrufe erledigt"
    # Runden: Nach den Teilen der Ebene jahr gibt es Länderlisten, dann werden die land_jahr-Abrufe
    # desselben Laufs fällig. Höchstens 3 Runden; erledigte Abrufe sind danach nicht mehr fällig.
    reihenfolge = {z["teil"]: i for i, z in enumerate(zeilen)}
    try:
        for runde in range(1, 4):
            if not faellige:
                break
            for i, ab in enumerate(sorted(faellige, key=lambda x: (reihenfolge[x.teil], x.jahr, x.land)), 1):
                log.info(f"[Runde {runde}, {i}/{len(faellige)}] {ab.schluessel()}")
                hole(ab, client, state, zaehler, ROH_DIR)
                speichere_state(state, STATE_FILE)
            faellige, _ = faellige_abrufe(zeilen, state, heute, a.teil)
            faellige = [ab for ab in faellige if state["abrufe"].get(ab.schluessel(), {}).get("status") != "fehler"]
    except KontingentErschoepft:
        grund = "Tageskontingent erschöpft (HTTP 429 oder DAILY_LIMIT), morgen weiter"
    except LaufGrenze:
        grund = f"--max-calls {a.max_calls} erreicht"
    finally:
        speichere_state(state, STATE_FILE)
    offen, wartend = faellige_abrufe(zeilen, state, heute, a.teil)
    bericht = {"lauf": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "ende": grund,
               "calls": client.lauf_calls, **zaehler, "offen": len(offen), "wartend": wartend}
    log.info("ZUSAMMENFASSUNG " + json.dumps(bericht, ensure_ascii=False))
    return 1 if zaehler["fehler"] else 0


if __name__ == "__main__":
    sys.exit(main())
