"""
Nachlader (ENTWURF 11.12.2026, noch nicht freigegeben; Check link 12.12.)
=====================================================
Prüft Quellen mit Datei-Downloads auf eine neue Ausgabe und legt jede neue Ausgabe **nur als
Rohdaten** in einem eigenen Ordner ab. Schreibt nichts in die DB; das Laden ist ein eigener Schritt
auf Julians Okay (Stufenmodell 01.12.). Gedacht für den täglichen Lauf auf dem Heimserver
(systemd-Timer), Muster wie der Comtrade-Abholer.

Auftragsliste: src/ci/loader/nachlader_auftraege.csv (eine Zeile je Quelle)
Rohdaten:      data/raw/<kürzel>/<ausgabe>/<datei> + _abruf.json (Herkunft je Ausgabe)
State:         data/state/nachlader.json
Log:           logs/nachlader.log (eine ZUSAMMENFASSUNG je Lauf als JSON-Zeile)

Check-Typen (die einzige quellenspezifische Logik, Bauplan 06.12.):
  head    HEAD auf eine Datei, Ausgabe = ETag, sonst Last-Modified + Größe
  inhalt  kleine Datei immer holen, Ausgabe = SHA-256 des Inhalts (für Server ohne HEAD)
  hdx     HDX/CKAN package_show, Ausgabe = metadata_modified; holt alle Ressourcen (oder Regex in auswahl)
  link    HTML-Seite lesen, alle Links (href) nach Regex in auswahl; Ausgabe = Liste der gefundenen URLs.
          Hat das Muster eine Gruppe (?P<ausgabe>…), zählen nur die Links mit dem höchsten Wert dieser
          Gruppe (z. B. UIS bdds/JJJJMM/). Für Quellen, deren Datei-URL je Ausgabe wechselt (12.12.).
          Erkennt nur neue Links; ändert sich eine Datei unter derselben URL, sieht link das nicht.

Grundsätze:
- Eine Ausgabe wird nie überschrieben: neuer Ordner je Ausgabe, ein vorhandener Ordner = Abbruch.
- Download erst in <datei>.part, Größe gegen Content-Length prüfen, leere Datei = Fehler (P2), dann umbenennen.
- Fehler je Quelle laut ins Log und in die Zusammenfassung, die übrigen Quellen laufen weiter;
  Exit 1, sobald eine Quelle fehlschlägt (systemd zeigt den Dienst dann als failed).
- Wiederholen nur bei 5xx und Verbindungsfehlern, nie bei 4xx.
- Plattenreserve: Download nur, wenn danach noch RESERVE_GB frei bleiben.
- Ehrlicher User-Agent mit Projekt-URL, seriell, PAUSE Sekunden zwischen Anfragen.

Aufruf (im venv, Repo-Wurzel):
    python3 -m ci.loader.nachlader --plan            # nur prüfen, was neu wäre; lädt nichts
    python3 -m ci.loader.nachlader --nur wb_wgi      # eine Quelle (Pilot)
    python3 -m ci.loader.nachlader                   # Tageslauf: alle fälligen Quellen
    python3 -m ci.loader.nachlader --alle            # Rhythmus ignorieren, alle prüfen
"""

import argparse
import csv
import datetime as dt
import hashlib
import json
import logging
import os
import re
import shutil
import sys
import time
from email.utils import parsedate_to_datetime
from html.parser import HTMLParser
from urllib.parse import urljoin
from pathlib import Path

import requests

from ci.gemeinsam.pfade import REPO_ROOT, ROHDATEN

log = logging.getLogger("nachlader")

AUFTRAEGE_CSV = Path(__file__).resolve().parent / "nachlader_auftraege.csv"
STATE_FILE = REPO_ROOT / "data" / "state" / "nachlader.json"
LOG_FILE = REPO_ROOT / "logs" / "nachlader.log"
HDX_API = "https://data.humdata.org/api/3/action/package_show"
USER_AGENT = "country-intelligence-nachlader/0.1 (+https://github.com/Julian-Endres/country-intelligence)"
PAUSE = 3
RESERVE_GB = 5
CHECK_TYPEN = {"head", "inhalt", "hdx", "link"}


class QuellenFehler(Exception):
    """Fehler einer Quelle: wird gemeldet, die übrigen Quellen laufen weiter."""


# ─── Auftragsliste und State ────────────────────────────────────────────────

def lese_auftraege(pfad=AUFTRAEGE_CSV):
    with open(pfad, newline="", encoding="utf-8") as f:
        zeilen = list(csv.DictReader(f))
    if not zeilen:
        raise SystemExit(f"Auftragsliste leer: {pfad}")
    kuerzel = [z["kuerzel"] for z in zeilen]
    if len(set(kuerzel)) != len(kuerzel):
        raise SystemExit(f"Kürzel doppelt in {pfad.name}")
    for z in zeilen:
        if z["check"] not in CHECK_TYPEN:
            raise SystemExit(f"{z['kuerzel']}: unbekannter Check-Typ {z['check']!r}")
        if not re.fullmatch(r"[a-z0-9_]+", z["kuerzel"]):
            raise SystemExit(f"Kürzel {z['kuerzel']!r}: nur a-z, 0-9, _")
    return zeilen


def lade_state(pfad=STATE_FILE):
    if pfad.is_file():
        return json.loads(pfad.read_text(encoding="utf-8"))
    return {"quellen": {}}


def speichere_state(state, pfad=STATE_FILE):
    pfad.parent.mkdir(parents=True, exist_ok=True)
    tmp = pfad.with_suffix(".tmp")
    tmp.write_text(json.dumps(state, indent=1, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, pfad)


def faellig(zeile, state, heute):
    e = state["quellen"].get(zeile["kuerzel"])
    if e is None or e.get("status") == "fehler":
        return True
    alter = (heute - dt.date.fromisoformat(e["geprueft"][:10])).days
    return alter >= int(zeile["rhythmus_tage"])


# ─── HTTP ───────────────────────────────────────────────────────────────────

class Client:
    def __init__(self, session=None, pause=PAUSE):
        self.http = session or requests.Session()
        self.http.headers["User-Agent"] = USER_AGENT
        self.pause = pause

    def anfrage(self, methode, url, versuche=3, **kw):
        """Antwort mit Status 200, sonst QuellenFehler. 4xx nie wiederholen."""
        letzter = None
        for v in range(1, versuche + 1):
            try:
                r = self.http.request(methode, url, timeout=(30, 300), allow_redirects=True, **kw)
            except requests.RequestException as e:
                letzter = f"Verbindung: {type(e).__name__}: {str(e)[:200]}"
                time.sleep(30 * v)
                continue
            finally:
                time.sleep(self.pause)
            if r.status_code == 200:
                return r
            if 400 <= r.status_code < 500:
                raise QuellenFehler(f"HTTP {r.status_code} bei {methode} {url}")
            letzter = f"HTTP {r.status_code}"
            r.close()
            time.sleep(30 * v)
        raise QuellenFehler(f"{methode} {url}: nach {versuche} Versuchen gescheitert ({letzter})")


def dateiname_aus(r, url):
    cd = r.headers.get("Content-Disposition", "")
    m = re.search(r'filename="?([^";]+)"?', cd)
    name = m.group(1) if m else url.rstrip("/").split("/")[-1].split("?")[0]
    name = Path(name).name  # nie Pfadteile aus dem Kopf übernehmen
    if not name or name in (".", "..", "download"):
        raise QuellenFehler(f"Kein brauchbarer Dateiname für {url} (Content-Disposition: {cd!r})")
    return name


# ─── Checks: (ausgabe_id, ausgabe_datum, dateien) ───────────────────────────
# dateien = [(url, erwartete_groesse oder None)]

def check_head(client, zeile):
    r = client.anfrage("HEAD", zeile["ziel"])
    groesse = r.headers.get("Content-Length")
    lm = r.headers.get("Last-Modified")
    etag = (r.headers.get("ETag") or "").strip('"')
    if not (etag or lm):
        raise QuellenFehler(f"{zeile['ziel']}: weder ETag noch Last-Modified, Änderung nicht erkennbar")
    ausgabe = etag or f"{lm}|{groesse}"
    datum = parsedate_to_datetime(lm).date().isoformat() if lm else dt.date.today().isoformat()
    return ausgabe, datum, [(r.url, int(groesse) if groesse else None)]


def check_inhalt(client, zeile):
    """Kleine Datei: Ausgabe = SHA-256 des Inhalts. Holt den Inhalt gleich mit."""
    r = client.anfrage("GET", zeile["ziel"])
    if not r.content:
        raise QuellenFehler(f"{zeile['ziel']}: HTTP 200 mit leerem Körper")
    sha = hashlib.sha256(r.content).hexdigest()
    return sha, dt.date.today().isoformat(), [(zeile["ziel"], len(r.content))], {zeile["ziel"]: r}


def check_hdx(client, zeile):
    r = client.anfrage("GET", HDX_API, params={"id": zeile["ziel"]})
    body = r.json()
    if not body.get("success"):
        raise QuellenFehler(f"HDX {zeile['ziel']}: success=false {str(body.get('error'))[:200]}")
    paket = body["result"]
    muster = re.compile(zeile["auswahl"]) if zeile["auswahl"] else None
    dateien = [(res["url"], int(res["size"]) if res.get("size") else None) for res in paket["resources"]
               if muster is None or muster.search(res.get("name", ""))]
    if not dateien:
        raise QuellenFehler(f"HDX {zeile['ziel']}: keine Ressource (Auswahl {zeile['auswahl']!r})")
    mm = paket["metadata_modified"]
    return mm, mm[:10], dateien


class _Links(HTMLParser):
    def __init__(self):
        super().__init__()
        self.hrefs = []

    def handle_starttag(self, tag, attrs):
        for name, wert in attrs:
            if name == "href" and wert:
                self.hrefs.append(wert)


def check_link(client, zeile):
    if not zeile["auswahl"]:
        raise QuellenFehler(f"{zeile['kuerzel']}: Check link braucht ein Muster in auswahl")
    muster = re.compile(zeile["auswahl"])
    r = client.anfrage("GET", zeile["ziel"])
    if not r.content:
        raise QuellenFehler(f"{zeile['ziel']}: HTTP 200 mit leerem Körper")
    p = _Links()
    p.feed(r.content.decode(getattr(r, "encoding", None) or "utf-8", errors="replace"))
    treffer = {}
    for href in p.hrefs:
        url = urljoin(r.url or zeile["ziel"], href.strip())
        m = muster.search(url)
        if m:
            treffer[url] = m.groupdict().get("ausgabe") or ""
    if not treffer:
        raise QuellenFehler(f"{zeile['ziel']}: kein Link passt auf {zeile['auswahl']!r} "
                            f"({len(p.hrefs)} Links auf der Seite; Seite geändert oder nur per JavaScript?)")
    neueste = max(treffer.values())
    urls = sorted(u for u, a in treffer.items() if a == neueste)
    verworfen = len(treffer) - len(urls)
    if verworfen:
        log.info(f"  {zeile['kuerzel']}: {verworfen} Link(s) älterer Ausgaben verworfen (neueste: {neueste})")
    return "|".join(urls), dt.date.today().isoformat(), [(u, None) for u in urls]


# ─── Ablage ─────────────────────────────────────────────────────────────────

def ausgabe_ordner(kuerzel, datum, ausgabe, roh=ROHDATEN):
    """Ordner ROHDATEN/<kürzel>/<datum>_<id8>/: Datum der Ausgabe plus Kurz-ID, damit zwei Ausgaben am selben
    Tag nie im selben Ordner landen."""
    return roh / kuerzel / f"{datum}_{hashlib.sha1(ausgabe.encode()).hexdigest()[:8]}"


def platz_pruefen(ordner, bytes_noetig):
    ordner.mkdir(parents=True, exist_ok=True)
    frei = shutil.disk_usage(ordner).free
    if bytes_noetig and frei - bytes_noetig < RESERVE_GB * 1024 ** 3:
        raise QuellenFehler(f"Zu wenig Platz: {frei / 1024**3:.1f} GB frei, {bytes_noetig / 1024**3:.1f} GB nötig, "
                            f"Reserve {RESERVE_GB} GB")


def speichere(client, url, groesse, ordner, vorab=None):
    """Datei nach ordner laden (über .part), Größe prüfen. Gibt Eintrag für _abruf.json zurück."""
    r = vorab or client.anfrage("GET", url, stream=True)
    name = dateiname_aus(r, url)
    ziel = ordner / name
    if ziel.exists():
        raise QuellenFehler(f"{ziel} existiert schon, wird nicht überschrieben")
    part = ziel.with_name(name + ".part")
    sha, n = hashlib.sha256(), 0
    with open(part, "wb") as f:
        stuecke = [r.content] if vorab else r.iter_content(chunk_size=1024 * 1024)
        for stueck in stuecke:
            f.write(stueck)
            sha.update(stueck)
            n += len(stueck)
    erwartet = r.headers.get("Content-Length")
    if n == 0 or (erwartet and "gzip" not in r.headers.get("Content-Encoding", "") and int(erwartet) != n):
        part.unlink()
        raise QuellenFehler(f"{url}: {n} Byte erhalten, erwartet {erwartet} (abgebrochen oder leer)")
    if groesse and abs(groesse - n) > max(1024, groesse * 0.01):
        log.warning(f"  {name}: Größe {n} weicht von der Angabe der Quelle ({groesse}) ab")
    os.replace(part, ziel)
    return {"datei": name, "url": url, "endgueltige_url": r.url, "bytes": n, "sha256": sha.hexdigest(),
            "etag": r.headers.get("ETag"), "last_modified": r.headers.get("Last-Modified")}


# ─── Lauf je Quelle ─────────────────────────────────────────────────────────

def bearbeite(zeile, client, state, plan, roh=ROHDATEN):
    """Prüft eine Quelle und lädt bei neuer Ausgabe. Gibt 'neu', 'unveraendert' oder 'neu (plan)' zurück."""
    k = zeile["kuerzel"]
    jetzt = dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds")
    vorab = {}
    if zeile["check"] == "head":
        ausgabe, datum, dateien = check_head(client, zeile)
    elif zeile["check"] == "inhalt":
        ausgabe, datum, dateien, vorab = check_inhalt(client, zeile)
    elif zeile["check"] == "link":
        ausgabe, datum, dateien = check_link(client, zeile)
    else:
        ausgabe, datum, dateien = check_hdx(client, zeile)

    alt = state["quellen"].get(k, {})
    if alt.get("ausgabe") == ausgabe:
        state["quellen"][k] = {**alt, "status": "unveraendert", "geprueft": jetzt}
        return "unveraendert"
    if plan:
        groesse = sum(g or 0 for _, g in dateien)
        log.info(f"  {k}: neue Ausgabe {datum} ({len(dateien)} Datei(en), {groesse / 1024**2:.1f} MB laut Quelle)")
        return "neu (plan)"

    ordner = ausgabe_ordner(k, datum, ausgabe, roh)
    if ordner.exists():
        raise QuellenFehler(f"{ordner} existiert, State kennt die Ausgabe aber nicht. Von Hand prüfen.")
    platz_pruefen(ordner.parent, sum(g or 0 for _, g in dateien))
    tmp = ordner.with_name(ordner.name + ".unfertig")
    if tmp.exists():
        raise QuellenFehler(f"{tmp} liegt von einem abgebrochenen Lauf da. Von Hand prüfen und entfernen.")
    tmp.mkdir(parents=True)
    eintraege = [speichere(client, url, g, tmp, vorab.get(url)) for url, g in dateien]
    meta = {"kuerzel": k, "ausgabe": ausgabe, "ausgabe_datum": datum, "abgerufen_utc": jetzt,
            "check": zeile["check"], "ziel": zeile["ziel"], "lizenz": zeile["lizenz"],
            "beschreibung": zeile["beschreibung"], "user_agent": USER_AGENT, "dateien": eintraege,
            "vorige_ausgabe": alt.get("ordner")}
    (tmp / "_abruf.json").write_text(json.dumps(meta, indent=1, ensure_ascii=False), encoding="utf-8")
    os.replace(tmp, ordner)
    rel = str(ordner.relative_to(REPO_ROOT)) if ordner.is_relative_to(REPO_ROOT) else str(ordner)
    state["quellen"][k] = {"status": "neu", "geprueft": jetzt, "ausgabe": ausgabe, "ausgabe_datum": datum,
                           "ordner": rel, "bytes": sum(e["bytes"] for e in eintraege)}
    log.info(f"  {k}: neue Ausgabe abgelegt in {rel} ({len(eintraege)} Datei(en), "
             f"{state['quellen'][k]['bytes'] / 1024**2:.1f} MB)")
    return "neu"


def main(argv=None):
    ap = argparse.ArgumentParser(description="Nachlader: prüft Quellen auf neue Ausgaben, legt nur Rohdaten ab.")
    ap.add_argument("--plan", action="store_true", help="nur prüfen, nichts herunterladen, State unverändert")
    ap.add_argument("--nur", help="nur dieses Kürzel")
    ap.add_argument("--alle", action="store_true", help="Rhythmus ignorieren")
    a = ap.parse_args(argv)

    LOG_FILE.parent.mkdir(parents=True, exist_ok=True)
    logging.basicConfig(level=logging.INFO, format="%(asctime)s %(levelname)s %(message)s",
                        handlers=[logging.StreamHandler(), logging.FileHandler(LOG_FILE, encoding="utf-8")])

    heute = dt.date.today()
    zeilen = lese_auftraege()
    if a.nur and a.nur not in {z["kuerzel"] for z in zeilen}:
        raise SystemExit(f"Kürzel {a.nur!r} steht nicht in der Auftragsliste")
    state = lade_state()
    client = Client()
    ergebnis = {}
    for z in zeilen:
        k = z["kuerzel"]
        if a.nur and k != a.nur:
            continue
        if not (a.alle or a.nur or faellig(z, state, heute)):
            ergebnis[k] = "nicht fällig"
            continue
        log.info(f"{k}: prüfe ({z['check']})")
        try:
            ergebnis[k] = bearbeite(z, client, state, a.plan)
        except (QuellenFehler, requests.RequestException, ValueError, KeyError) as e:
            ergebnis[k] = "fehler"
            log.error(f"FEHLER {k}: {type(e).__name__}: {e}")
            if not a.plan:
                state["quellen"][k] = {**state["quellen"].get(k, {}), "status": "fehler",
                                       "geprueft": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"),
                                       "fehler": str(e)[:300]}
        if not a.plan:
            speichere_state(state)

    zaehl = {s: sum(1 for v in ergebnis.values() if v == s) for s in sorted(set(ergebnis.values()))}
    bericht = {"lauf": dt.datetime.now(dt.timezone.utc).isoformat(timespec="seconds"), "plan": a.plan,
               "zaehlung": zaehl, "quellen": ergebnis}
    log.info("ZUSAMMENFASSUNG " + json.dumps(bericht, ensure_ascii=False))
    return 1 if "fehler" in ergebnis.values() else 0


if __name__ == "__main__":
    sys.exit(main())
