"""
ENTWURF (Claude, 13.12.2026, JSON-Ausgabe 15.12.) – erzeugt die Übersicht der Autodownloads als HTML-Seite oder JSON.

Ansicht 5 der Projektübersicht (Entwurf docs/ENTWURF_2026-12-13_claude_code_ausbau.md):
was der Heimserver gerade holt, was aussteht und was geholt ist und aufs Laden wartet.

Liest nur Dateien auf dem Mac, schreibt nur die HTML-Seite:
  logs/comtrade_abgleich.log, logs/nachlader_abgleich.log, logs/openalex_abgleich.log
  src/ci/loader/{comtrade,nachlader,openalex}_auftraege.csv, DAILY_LIMIT in den Abholern
  scripts/server/*.timer, scripts/launchd/de.julian.ci-*-abgleich.plist
  data/raw/comtrade_api/, data/raw/openalex/, data/raw/<kürzel>/*/_abruf.json (Nachlader)
Keine DB, kein SSH. Den Serverzustand sieht die Seite nur über die Mac-Abgleiche;
was dort nicht steht, heißt „unbelegt“ (Entscheidung 12.12.).

Aufruf (Repo-Ordner, Shell, venv aktiv):
    PYTHONPATH=src python3 scripts/download_uebersicht.py
    PYTHONPATH=src python3 scripts/download_uebersicht.py --ausgabe reports/uebersicht/test.html
    PYTHONPATH=src python3 scripts/download_uebersicht.py --json   # für das Download-Dashboard (launchd 14:15)

Standardziel: reports/uebersicht/JJJJ-MM-TT_downloads.html (ein vorhandenes wird nicht überschrieben,
dann mit Uhrzeit im Namen). Fehlende Dateien brechen nicht ab, sie stehen laut auf der Seite und auf stderr.
"""
import argparse
import csv
import html
import json
import os
import re
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from zoneinfo import ZoneInfo

from ci.gemeinsam.pfade import REPO_ROOT

BERLIN = ZoneInfo("Europe/Berlin")
LOGS = REPO_ROOT / "logs"
LOADER = REPO_ROOT / "src" / "ci" / "loader"
RAW = REPO_ROOT / "data" / "raw"

# Comtrade-Timer liegt nicht im Repo; Zeit aus der Entscheidung 03.12. (docs/ENTSCHEIDUNGEN.md).
COMTRADE_TIMER = ("03:30 UTC", "Entscheidung 03.12., Timer-Datei nicht im Repo")

ABHOLER = [
    # name, log, auftragsliste, abholer-modul, rohordner, timer-datei, plist
    ("Comtrade", "comtrade_abgleich.log", "comtrade_auftraege.csv", "comtrade_abholer.py",
     "comtrade_api", None, "de.julian.ci-comtrade-abgleich.plist"),
    ("Nachlader", "nachlader_abgleich.log", "nachlader_auftraege.csv", "nachlader.py",
     None, "nachlader.timer", "de.julian.ci-nachlader-abgleich.plist"),
    ("OpenAlex", "openalex_abgleich.log", "openalex_auftraege.csv", "openalex_abholer.py",
     "openalex", "openalex-abholer.timer", "de.julian.ci-openalex-abgleich.plist"),
]

FEHLT = []  # (was, pfad) – alles, was gelesen werden sollte und fehlt


def fehlt(was, pfad):
    FEHLT.append((was, pfad))
    print(f"FEHLT: {was}: {pfad}", file=sys.stderr)


def rel(p):
    return str(Path(p).relative_to(REPO_ROOT)) if str(p).startswith(str(REPO_ROOT)) else str(p)


def e(x):
    return html.escape(str(x))


# ---------- Lesen ----------

def lies_log(pfad):
    """Zerlegt ein Abgleich-Log in Läufe. Jede Zeile 'JJJJ-MM-TT HH:MM:SS text'; Zeilen ohne Zeitstempel
    (ssh-Meldungen) hängen am laufenden Lauf."""
    if not pfad.exists():
        fehlt("Abgleich-Log", rel(pfad))
        return None
    laeufe = []
    for zeile in pfad.read_text(encoding="utf-8", errors="replace").splitlines():
        m = re.match(r"(\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}) (.*)", zeile)
        if m:
            ts = datetime.strptime(m.group(1), "%Y-%m-%d %H:%M:%S").replace(tzinfo=BERLIN)
            text = m.group(2)
            if text == "Start":
                laeufe.append({"start": ts, "ende": None, "status": "offen", "zeilen": [], "alarme": []})
                continue
            if not laeufe:
                laeufe.append({"start": ts, "ende": None, "status": "offen", "zeilen": [], "alarme": []})
            lauf = laeufe[-1]
            lauf["zeilen"].append(text)
            lauf["ende"] = ts
            if text.startswith("ALARM"):
                lauf["alarme"].append(text[6:])
            if text == "OK":
                lauf["status"] = "OK"
            elif text == "ENDE mit ALARM":
                lauf["status"] = "ALARM"
        elif laeufe:
            laeufe[-1]["zeilen"].append(zeile)
    return laeufe


def feld(lauf, praefix):
    """Letzte Zeile eines Laufs, die mit praefix beginnt (ohne praefix)."""
    for z in reversed(lauf["zeilen"]):
        if z.startswith(praefix):
            return z[len(praefix):].strip()
    return None


def lies_csv(pfad):
    if not pfad.exists():
        fehlt("Auftragsliste", rel(pfad))
        return []
    with pfad.open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def tageslimit(modul):
    p = LOADER / modul
    if not p.exists():
        fehlt("Abholer-Modul", rel(p))
        return None
    m = re.search(r"^DAILY_LIMIT\s*=\s*(\d+)", p.read_text(encoding="utf-8"), re.M)
    return int(m.group(1)) if m else None


def timerzeit(datei):
    if datei is None:
        return COMTRADE_TIMER
    p = REPO_ROOT / "scripts" / "server" / datei
    if not p.exists():
        fehlt("Timer-Datei", rel(p))
        return ("unbelegt", "Timer-Datei fehlt")
    m = re.search(r"OnCalendar=\S+ (\d{2}:\d{2}):\d{2} UTC", p.read_text(encoding="utf-8"))
    return (f"{m.group(1)} UTC", rel(p)) if m else ("unbelegt", f"{rel(p)} ohne lesbares OnCalendar")


def plistzeit(datei):
    p = REPO_ROOT / "scripts" / "launchd" / datei
    if not p.exists():
        fehlt("launchd-Plist", rel(p))
        return "unbelegt"
    t = p.read_text(encoding="utf-8")
    h = re.search(r"<key>Hour</key>\s*<integer>(\d+)</integer>", t)
    m = re.search(r"<key>Minute</key>\s*<integer>(\d+)</integer>", t)
    return f"{int(h.group(1)):02d}:{int(m.group(1)) if m else 0:02d}" if h else "unbelegt"


def utc_nach_berlin(utc_text, heute):
    m = re.match(r"(\d{2}):(\d{2}) UTC", utc_text)
    if not m:
        return utc_text
    t = datetime(heute.year, heute.month, heute.day, int(m.group(1)), int(m.group(2)), tzinfo=timezone.utc)
    return t.astimezone(BERLIN).strftime("%H:%M")


def ordnergroesse(pfad):
    gesamt, n = 0, 0
    for wurzel, _, dateien in os.walk(pfad):
        for d in dateien:
            try:
                gesamt += (Path(wurzel) / d).stat().st_size
                n += 1
            except OSError as fehler:
                print(f"WARNUNG: {Path(wurzel) / d}: {fehler}", file=sys.stderr)
    return gesamt, n


def groesse(b):
    for einheit, f in (("GB", 1e9), ("MB", 1e6), ("KB", 1e3)):
        if b >= f:
            return f"{b / f:,.1f} {einheit}".replace(",", "X").replace(".", ",").replace("X", ".")
    return f"{b} B"


def zahl(n):
    return f"{n:,}".replace(",", ".")


def datumsordner(pfad):
    if not pfad.exists():
        return []
    return sorted(d.name for d in pfad.iterdir() if d.is_dir() and re.match(r"\d{4}-\d{2}-\d{2}$", d.name))


def nachlader_ausgaben(kuerzel):
    """Je Ausgabe-Ordner das _abruf.json. Ordner ohne _abruf.json werden gemeldet, nicht übersprungen."""
    basis = RAW / kuerzel
    if not basis.exists():
        return []
    aus = []
    for d in sorted(basis.iterdir()):
        if not d.is_dir():
            continue
        j = d / "_abruf.json"
        if not j.exists():
            fehlt(f"_abruf.json in Ausgabe von {kuerzel}", rel(j))
            aus.append({"ordner": d.name, "abruf": None, "bytes": ordnergroesse(d)[0]})
            continue
        aus.append({"ordner": d.name, "abruf": json.loads(j.read_text(encoding="utf-8")),
                    "bytes": ordnergroesse(d)[0]})
    return aus


def lizenzstatus(text):
    if not text:
        return ("fehlt", "minus")
    t = text.lower()
    if any(w in t for w in ("prüfen", "klären", "by-sa", "nc ")):
        return ("vor dem Laden klären", "minus")
    return ("laut Auftragsliste", "neutral")


# ---------- Bausteine HTML ----------

def chip(text, art):
    return f'<span class="chip {art}">{e(text)}</span>'


def zeit(ts):
    return ts.strftime("%d.%m., %H:%M") if ts else "–"


def alter(ts, jetzt):
    if not ts:
        return ""
    s = (jetzt - ts).total_seconds()
    if s < 3600:
        return "vor weniger als 1 Std."
    if s < 86400:
        return f"vor {int(s // 3600)} Std."
    return f"vor {int(s // 86400)} Tg."


def verlauf(laeufe, jetzt, tage=7):
    zellen = []
    for i in range(tage - 1, -1, -1):
        tag = (jetzt - timedelta(days=i)).date()
        am_tag = [l for l in (laeufe or []) if l["start"].date() == tag]
        if not am_tag:
            zellen.append(f'<span class="tag leer" title="{tag:%d.%m.}: kein Lauf im Log">{tag:%d.}</span>')
        else:
            st = am_tag[-1]["status"]
            art = {"OK": "ok", "ALARM": "alarm"}.get(st, "leer")
            zellen.append(f'<span class="tag {art}" title="{tag:%d.%m.}: {e(st)}">{tag:%d.}</span>')
    return '<span class="verlauf">' + "".join(zellen) + "</span>"


CSS = """
:root{--bg:#f7f5ef;--surface-1:#fffdf8;--line:#d3d0c6;--track:#e6e3db;--text-primary:#222725;
--text-secondary:#424945;--text-muted:#626762;--fokus:#315b88;--plus-t:#24664f;--minus-t:#a04630;--neutral:#777b75;color-scheme:light}
*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--text-primary);font:17px/1.5 Georgia,serif}
.wrap{max-width:1220px;margin:0 auto;padding:24px 20px 48px}
h1,h2{font-family:'Arial Narrow','Roboto Condensed',Arial,sans-serif;font-weight:800;letter-spacing:-.02em}
h1{font-size:clamp(34px,4.4vw,56px);line-height:1.06;margin:12px 0 8px}h1 em{font-style:normal;color:var(--fokus)}
h2{font-size:clamp(25px,2.6vw,31px);line-height:1.15;border-top:2px solid var(--text-primary);margin:34px 0 8px;padding-top:10px}
.kicker,.klein{font:700 12px/1.5 Arial,sans-serif;letter-spacing:.06em;text-transform:uppercase;color:var(--text-secondary)}
.frage{color:var(--text-secondary);margin:0 0 18px;max-width:820px}
.kacheln{display:grid;grid-template-columns:repeat(4,minmax(0,1fr));gap:12px;margin:18px 0}
.k{background:var(--surface-1);border:1px solid var(--line);padding:12px 14px}
.k b{display:block;font:800 30px/1.1 'Arial Narrow',Arial,sans-serif;font-variant-numeric:tabular-nums;margin:4px 0}
.k small{font:13px/1.35 Arial,sans-serif;color:var(--text-muted)}
table{width:100%;border-collapse:collapse;font:14px/1.35 Arial,sans-serif;background:var(--surface-1)}
th,td{text-align:left;border-bottom:1px solid var(--line);padding:7px 8px;vertical-align:top}
th{font-size:11px;letter-spacing:.06em;text-transform:uppercase;color:var(--text-secondary);border-bottom:2px solid var(--text-primary)}
td.n{font-variant-numeric:tabular-nums;white-space:nowrap}.box{overflow-x:auto}
.chip{display:inline-block;font:700 12px/1.4 Arial,sans-serif;padding:1px 8px;border-radius:999px;white-space:nowrap}
.chip.plus{background:#e1efe8;color:var(--plus-t)}.chip.minus{background:#f6e4de;color:var(--minus-t)}
.chip.neutral{background:var(--track);color:var(--text-secondary)}
.chip.unbelegt{border:1px dashed var(--minus-t);color:var(--minus-t);padding:0 7px}
.verlauf{display:inline-flex;gap:3px}.tag{font:11px/18px Arial,sans-serif;width:22px;text-align:center;border-radius:3px}
.tag.ok{background:#cfe3d8;color:#1a4c3b}.tag.alarm{background:#efc9bd;color:#7a2f1c}.tag.leer{background:var(--track);color:var(--text-muted)}
ul{margin:6px 0 0;padding-left:20px}li{margin:3px 0}code{font-size:.9em;overflow-wrap:anywhere}
.fuss{font:13px/1.5 Arial,sans-serif;color:var(--text-muted);margin-top:36px;border-top:1px solid var(--line);padding-top:10px}
@media (max-width:980px){.kacheln{grid-template-columns:repeat(2,minmax(0,1fr))}}
@media (max-width:620px){.kacheln{grid-template-columns:1fr}body{font-size:16px}}
"""


# ---------- Seite ----------

def baue(jetzt):
    heute = jetzt.date()
    teile, quellen_gelesen = [], []
    zeilen_jetzt, zeilen_aus, zeilen_pipe = [], [], []
    n_belegt, n_alarm_7, comtrade_offen, comtrade_offen_zeit = 0, 0, None, None
    mac_bytes_gesamt = 0

    for name, logname, auftrag, modul, roh, timer, plist in ABHOLER:
        logp = LOGS / logname
        laeufe = lies_log(logp)
        quellen_gelesen.append(rel(logp))
        auftraege = lies_csv(LOADER / auftrag)
        quellen_gelesen.append(rel(LOADER / auftrag))
        limit = tageslimit(modul)
        t_utc, t_herkunft = timerzeit(timer)
        mac_zeit = plistzeit(plist)

        letzter = laeufe[-1] if laeufe else None
        n_alarm_7 += sum(1 for l in (laeufe or []) if l["status"] == "ALARM" and (jetzt - l["start"]).days < 7)
        juengster_ok = next((l for l in reversed(laeufe or []) if l["status"] == "OK"), None)
        belegt = bool(juengster_ok and (jetzt - juengster_ok["start"]).days < 2)
        n_belegt += belegt

        if letzter is None:
            stand = chip("unbelegt: kein Log", "unbelegt")
        elif letzter["status"] == "OK":
            stand = chip("OK", "plus")
        elif letzter["status"] == "ALARM":
            stand = chip("ALARM", "minus")
        else:
            stand = chip("Lauf ohne Ende im Log", "unbelegt")
        alarmtext = ("<br><small>" + e("; ".join(letzter["alarme"])) + "</small>") if letzter and letzter["alarme"] else ""

        fortschritt = "–"
        zus = feld(letzter, "Letzte Zusammenfassung:") if letzter else None
        if zus and zus.startswith("{"):
            try:
                z = json.loads(zus)
                lauf_ts = z.get("lauf")
                lauf_txt = zeit(datetime.fromisoformat(lauf_ts).astimezone(BERLIN)) if lauf_ts else "?"
                fortschritt = "Server-Lauf " + e(lauf_txt) + ": " + e(", ".join(f"{v} {k}" for k, v in z.get("zaehlung", {}).items()))
            except json.JSONDecodeError:
                fortschritt = "Zusammenfassung nicht lesbar: " + e(zus[:120])
        elif zus:
            fortschritt = e(zus)
            m = re.search(r"offen=(\d+)", zus)
            if m and name == "Comtrade":
                comtrade_offen, comtrade_offen_zeit = int(m.group(1)), letzter["ende"]
        hinweis = feld(letzter, "HINWEIS:") if letzter else None
        if hinweis:
            fortschritt += "<br><small>" + e(hinweis) + "</small>"
        rsync = feld(letzter, "rsync ok,") if letzter else None

        zeilen_jetzt.append(
            f"<tr><th scope='row'>{e(name)}</th>"
            f"<td class='n'>{e(utc_nach_berlin(t_utc, heute))}<br><small>{e(t_utc)}</small></td>"
            f"<td class='n'>{e(mac_zeit)}</td>"
            f"<td>{stand}{alarmtext}<br><small>{zeit(letzter['ende'] if letzter else None)} {alter(letzter['ende'] if letzter else None, jetzt)}</small></td>"
            f"<td>{fortschritt}</td>"
            f"<td>{verlauf(laeufe, jetzt)}</td>"
            f"<td class='n'>{zahl(limit) if limit else 'kein Limit im Code'}</td></tr>")

        # Steht aus / Pipeline je Abholer
        if name == "Nachlader":
            for a in auftraege:
                k = a["kuerzel"]
                ausg = nachlader_ausgaben(k)
                lz, lz_art = lizenzstatus(a.get("lizenz", ""))
                if not ausg:
                    zeilen_aus.append(
                        f"<tr><th scope='row'><code>{e(k)}</code></th><td>{e(a.get('beschreibung', '')[:110])}</td>"
                        f"<td>{chip('noch nichts auf dem Mac', 'unbelegt')}</td>"
                        f"<td class='n'>alle {e(a.get('rhythmus_tage', '?'))} Tg.</td></tr>")
                    continue
                neu = ausg[-1]
                ab = neu["abruf"] or {}
                abg = ab.get("abgerufen_utc")
                abg_dt = datetime.fromisoformat(abg).astimezone(BERLIN) if abg else None
                mac_bytes_gesamt += sum(x["bytes"] for x in ausg)
                faellig = ""
                if abg_dt and a.get("rhythmus_tage", "").isdigit():
                    faellig = (abg_dt + timedelta(days=int(a["rhythmus_tage"]))).strftime("%d.%m.")
                zeilen_pipe.append(
                    f"<tr><th scope='row'><code>{e(k)}</code></th><td>Nachlader</td>"
                    f"<td class='n'>{e(ab.get('ausgabe_datum', neu['ordner']))}</td>"
                    f"<td class='n'>{zeit(abg_dt)}</td><td class='n'>{groesse(neu['bytes'])}</td>"
                    f"<td class='n'>{len(ausg)}</td><td class='n'>{e(faellig) or '–'}</td>"
                    f"<td>{chip(lz, lz_art)}<br><small>{e(a.get('lizenz', ''))}</small></td></tr>")
            quellen_gelesen.append("data/raw/<kürzel>/*/_abruf.json")
        else:
            ordner = RAW / roh
            tage = datumsordner(ordner)
            b, n = ordnergroesse(ordner) if ordner.exists() else (0, 0)
            mac_bytes_gesamt += b
            quellen_gelesen.append(rel(ordner) + "/")
            lizenz_csv = any("lizenz" in (k or "").lower() for k in (auftraege[0].keys() if auftraege else []))
            lz, lz_art = ("fehlt in der Auftragsliste", "minus") if not lizenz_csv else ("laut Auftragsliste", "neutral")
            teile_txt = ", ".join(sorted({a.get("teil", "?") for a in auftraege}))
            if not tage:
                zeilen_aus.append(
                    f"<tr><th scope='row'>{e(name)}</th><td>Teile: {e(teile_txt)}</td>"
                    f"<td>{chip('noch kein Ordner auf dem Mac', 'unbelegt')}</td><td class='n'>täglich</td></tr>")
            else:
                zeilen_pipe.append(
                    f"<tr><th scope='row'>{e(name)}</th><td>{e(name)}-Abholer</td>"
                    f"<td class='n'>{e(tage[0])} bis {e(tage[-1])}</td><td class='n'>{e(tage[-1])}</td>"
                    f"<td class='n'>{groesse(b)}</td><td class='n'>{zahl(n)} Dateien</td><td class='n'>täglich</td>"
                    f"<td>{chip(lz, lz_art)}</td></tr>")
            if name == "Comtrade" and comtrade_offen is not None:
                tage_rest = -(-comtrade_offen // limit) if limit else None
                zeilen_aus.insert(0,
                    f"<tr><th scope='row'>Comtrade</th><td>{zahl(comtrade_offen)} Abrufe offen "
                    f"(Abgleich {zeit(comtrade_offen_zeit)})</td>"
                    f"<td>{chip('belegt', 'plus')}</td>"
                    f"<td class='n'>{('ca. ' + str(tage_rest) + ' Tg. (Schätzung: offen ÷ ' + zahl(limit) + ')') if tage_rest else '–'}</td></tr>")

    # Befund-Überschrift aus den Zahlen
    if n_belegt == len(ABHOLER):
        befund = "Alle drei Abholer laufen <em>belegt</em>"
    else:
        befund = f"{n_belegt} von {len(ABHOLER)} Abholern laufen <em>belegt</em>, der Rest ist unbelegt"
    befund += "; geholt wird nur Rohware, geladen wird nichts."

    kacheln = [
        ("Abholer belegt", f"{n_belegt} / {len(ABHOLER)}", "OK-Abgleich in den letzten 2 Tagen"),
        ("Comtrade offen", zahl(comtrade_offen) if comtrade_offen is not None else "unbelegt",
         f"Abrufe, Abgleich {zeit(comtrade_offen_zeit)}" if comtrade_offen_zeit else "kein lesbarer Abgleich"),
        ("Auf dem Mac", groesse(mac_bytes_gesamt), "Rohdaten aller drei Abholer, gezählt jetzt"),
        ("Alarme 7 Tage", str(n_alarm_7), "Abgleich-Läufe mit ALARM"),
    ]

    fehlt_html = ("<ul>" + "".join(f"<li>{e(w)}: <code>{e(p)}</code></li>" for w, p in FEHLT) + "</ul>") if FEHLT else "keine"

    return f"""<!doctype html>
<html lang="de"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Autodownloads: läuft, steht aus, Pipeline</title><style>{CSS}</style></head>
<body><div class="wrap">
<div class="kicker">Heimserver koelschensa · erzeugt {jetzt:%d.%m.%Y, %H:%M} (Berliner Zeit) · ENTWURF</div>
<h1>{befund}</h1>
<p class="frage">Was holt der Server gerade, was steht noch aus, und was liegt geholt auf dem Mac und wartet aufs Laden? Alle Zahlen stammen aus den Mac-Abgleich-Logs, den Auftragslisten und den Rohdaten-Ordnern auf dem Mac. Den Server selbst liest diese Seite nicht; was dort nicht steht, ist als <span class="chip unbelegt">unbelegt</span> markiert.</p>
<div class="kacheln">{''.join(f'<div class="k"><span class="klein">{e(t)}</span><b>{e(w)}</b><small>{e(s)}</small></div>' for t, w, s in kacheln)}</div>

<h2>1 · Läuft jetzt</h2>
<p class="frage">Je Abholer der letzte Mac-Abgleich. Die Serverzeit kommt aus der Timer-Datei, nicht aus einem belegten Lauf.</p>
<div class="box"><table>
<thead><tr><th>Abholer</th><th>Server</th><th>Mac-Abgleich</th><th>Letzter Abgleich</th><th>Fortschritt laut Abgleich</th><th>Letzte 7 Tage</th><th>Tageslimit</th></tr></thead>
<tbody>{''.join(zeilen_jetzt)}</tbody></table></div>

<h2>2 · Steht aus</h2>
<p class="frage">Offene Abrufe und Quellen in den Auftragslisten, von denen auf dem Mac noch nichts angekommen ist.</p>
<div class="box"><table>
<thead><tr><th>Was</th><th>Umfang</th><th>Stand</th><th>Dauer / Rhythmus</th></tr></thead>
<tbody>{''.join(zeilen_aus) or '<tr><td colspan="4">Nichts offen.</td></tr>'}</tbody></table></div>

<h2>3 · In der Pipeline</h2>
<p class="frage">Geholt und auf dem Mac, aber nicht in der DB: geladen wird erst mit der nächsten DB-Version, nach deiner Freigabe je Quelle (Lizenz, Zielschema, Abrufstand).</p>
<div class="box"><table>
<thead><tr><th>Quelle</th><th>Weg</th><th>Ausgabe</th><th>Abgerufen</th><th>Größe</th><th>Ausgaben</th><th>Nächste Prüfung</th><th>Lizenz</th></tr></thead>
<tbody>{''.join(zeilen_pipe) or '<tr><td colspan="8">Nichts geholt.</td></tr>'}</tbody></table></div>
<p class="klein" style="text-transform:none;letter-spacing:0;font-weight:400">„Nächste Prüfung“ = Abrufdatum + Rhythmus der Auftragsliste; der Server prüft nach eigenem Stand, das Datum ist eine Schätzung. Der Lizenz-Hinweis ist nur ein Textabgleich der Auftragsliste, keine Prüfung.</p>

<h2>Was diese Seite nicht weiß</h2>
<ul>
<li>Den Zustand auf koelschensa (Timer aktiv, Dienste, State-Dateien, ob neue Auftragszeilen per <code>git pull</code> angekommen sind).</li>
<li>Ob etwas davon schon in der DB ist: die Seite liest keine DB. Nach Entscheidung 11./12.12. lädt kein Abholer.</li>
<li>Fehlende Dateien beim Erzeugen: {fehlt_html}</li>
</ul>

<div class="fuss">Erzeugt von <code>scripts/download_uebersicht.py</code>. Gelesen: {', '.join(f'<code>{e(q)}</code>' for q in dict.fromkeys(quellen_gelesen))}, <code>scripts/server/*.timer</code>, <code>scripts/launchd/*-abgleich.plist</code>, <code>DAILY_LIMIT</code> in den Abholern. Comtrade-Serverzeit: {e(COMTRADE_TIMER[1])}. Sommerzeit verschiebt die Serverzeiten um eine Stunde.</div>
</div></body></html>
"""


# ---------- JSON für das Download-Dashboard (Artefakt d3e8e7d3-…) ----------

def iso(ts):
    return ts.isoformat(timespec="seconds") if ts else None


def verlauf_kurz(laeufe, jetzt, tage=7):
    """Ein Zeichen je Tag, ältester zuerst: O = OK, A = ALARM, ? = Lauf ohne Ende im Log, - = kein Lauf."""
    aus = []
    for i in range(tage - 1, -1, -1):
        tag = (jetzt - timedelta(days=i)).date()
        am_tag = [l for l in (laeufe or []) if l["start"].date() == tag]
        aus.append({"OK": "O", "ALARM": "A"}.get(am_tag[-1]["status"], "?") if am_tag else "-")
    return "".join(aus)


def daten(jetzt):
    """Gleiche Quellen wie baue(), aber als Daten. Felder wie die Datei vom 13.12. (schema ci-downloads/1),
    dazu das Feld stand (erzeugt + fehlt), das der Tagesabgleich prüft und das Dokument datasets/stand zeigt."""
    FEHLT.clear()
    heute = jetzt.date()
    gelesen, abholer, aussteht, pipeline = [], [], [], []

    for name, logname, auftrag, modul, roh, timer, plist in ABHOLER:
        logp = LOGS / logname
        laeufe = lies_log(logp)
        gelesen.append(rel(logp))
        auftraege = lies_csv(LOADER / auftrag)
        gelesen.append(rel(LOADER / auftrag))
        limit = tageslimit(modul)
        t_utc, t_herkunft = timerzeit(timer)
        letzter = laeufe[-1] if laeufe else None
        letzter_ok = next((l for l in reversed(laeufe or []) if l["status"] == "OK"), None)

        if letzter is None:
            status = "unbelegt"
        elif letzter["status"] in ("OK", "ALARM"):
            status = letzter["status"]
        else:
            # Lauf hat begonnen, aber kein OK / ENDE im Log (Mac schlief, Skript hängt oder läuft noch)
            status = "unbelegt"
        alarme = list(letzter["alarme"]) if letzter else []
        if letzter and letzter["status"] == "offen":
            alarme.append("Lauf ohne Ende im Log")
            erreichbar = [z for z in letzter["zeilen"] if "nicht erreichbar" in z]
            if erreichbar:
                alarme.append(erreichbar[-1])

        # Fortschritt aus dem letzten Lauf; steht dort keiner (Lauf ohne Ende), aus dem letzten OK-Lauf,
        # und das wird im Text gesagt.
        quelle_lauf = letzter
        zus = feld(letzter, "Letzte Zusammenfassung:") if letzter else None
        if zus is None and letzter_ok is not None:
            quelle_lauf, zus = letzter_ok, feld(letzter_ok, "Letzte Zusammenfassung:")
        server_lauf, offen, fortschritt = None, None, zus
        if zus and zus.startswith("{"):
            try:
                z = json.loads(zus)
                server_lauf = z.get("lauf")
                fortschritt = ", ".join(f"{v} {k}" for k, v in z.get("zaehlung", {}).items())
            except json.JSONDecodeError:
                fortschritt = "Zusammenfassung nicht lesbar: " + zus[:120]
        elif zus:
            m = re.search(r"offen=(\d+)", zus)
            offen = int(m.group(1)) if m else None
        if fortschritt and quelle_lauf is not letzter:
            fortschritt += f" (aus dem letzten OK-Abgleich {zeit(quelle_lauf['ende'])})"

        eintrag = {
            "abholer": name, "status": status,
            "letzter_abgleich": iso(letzter["ende"] if letzter else None),
            "letzter_ok": iso(letzter_ok["ende"] if letzter_ok else None),
            "alarme": "; ".join(alarme) or None,
            "fortschritt": fortschritt, "server_lauf": server_lauf,
            "hinweis": feld(letzter, "HINWEIS:") if letzter else None,
            "offen": offen, "tageslimit": limit,
            "server_utc": t_utc, "server_berlin": utc_nach_berlin(t_utc, heute), "server_zeit_quelle": t_herkunft,
            "mac_abgleich": plistzeit(plist),
            "verlauf_7": verlauf_kurz(laeufe, jetzt),
            "alarme_7": sum(1 for l in (laeufe or []) if l["status"] == "ALARM" and (jetzt - l["start"]).days < 7),
            "groesse_bytes": None, "dateien": None, "log": rel(logp),
        }

        if name == "Nachlader":
            gelesen.append("data/raw/<kürzel>/*/_abruf.json")
            for a in auftraege:
                k = a["kuerzel"]
                ausg = nachlader_ausgaben(k)
                lz, _ = lizenzstatus(a.get("lizenz", ""))
                if not ausg:
                    aussteht.append({"was": k, "abholer": name, "umfang": a.get("beschreibung", ""),
                                     "stand": "noch nichts auf dem Mac", "offen": None,
                                     "rhythmus": f"alle {a.get('rhythmus_tage', '?')} Tg.", "schaetzung_tage": None,
                                     "beleg": rel(LOADER / auftrag)})
                    continue
                neu = ausg[-1]
                ab = neu["abruf"] or {}
                abg = ab.get("abgerufen_utc")
                abg_dt = datetime.fromisoformat(abg).astimezone(BERLIN) if abg else None
                faellig = None
                if abg_dt and a.get("rhythmus_tage", "").isdigit():
                    faellig = (abg_dt + timedelta(days=int(a["rhythmus_tage"]))).date().isoformat()
                pipeline.append({"quelle": k, "weg": "Nachlader", "ausgabe": ab.get("ausgabe_datum", neu["ordner"]),
                                 "abgerufen": iso(abg_dt), "groesse_bytes": neu["bytes"], "ausgaben": len(ausg),
                                 "naechste_pruefung": faellig, "lizenz_status": lz, "lizenz": a.get("lizenz") or None,
                                 "beleg": f"data/raw/{k}/{neu['ordner']}/_abruf.json"})
            eintrag["groesse_bytes"] = sum(p["groesse_bytes"] for p in pipeline if p["weg"] == "Nachlader")
            eintrag["dateien"] = sum(p["ausgaben"] for p in pipeline if p["weg"] == "Nachlader")
        else:
            ordner = RAW / roh
            gelesen.append(rel(ordner) + "/")
            tage = datumsordner(ordner)
            b, n = ordnergroesse(ordner) if ordner.exists() else (0, 0)
            if ordner.exists():
                eintrag["groesse_bytes"], eintrag["dateien"] = b, n
            lizenz_csv = any("lizenz" in (k or "").lower() for k in (auftraege[0].keys() if auftraege else []))
            lz = "laut Auftragsliste" if lizenz_csv else "fehlt in der Auftragsliste"
            if not tage:
                aussteht.append({"was": name, "abholer": name,
                                 "umfang": "Teile: " + ", ".join(sorted({a.get("teil", "?") for a in auftraege})),
                                 "stand": "noch kein Ordner auf dem Mac", "offen": None, "rhythmus": "täglich",
                                 "schaetzung_tage": None, "beleg": rel(ordner) + "/"})
            else:
                pipeline.append({"quelle": name, "weg": f"{name}-Abholer", "ausgabe": f"{tage[0]} bis {tage[-1]}",
                                 "abgerufen": tage[-1], "groesse_bytes": b, "ausgaben": len(tage),
                                 "naechste_pruefung": None, "lizenz_status": lz, "lizenz": None,
                                 "beleg": rel(ordner) + "/"})
            if offen is not None:
                aussteht.insert(0, {"was": name, "abholer": name, "umfang": f"{zahl(offen)} Abrufe offen",
                                    "stand": "belegt", "offen": offen, "rhythmus": "täglich",
                                    "schaetzung_tage": -(-offen // limit) if limit else None,
                                    "beleg": f"{rel(logp)}, Abgleich {zeit(quelle_lauf['ende'])}"})
        abholer.append(eintrag)

    fehlt_liste = [{"was": w, "pfad": p} for w, p in FEHLT]
    erzeugt = iso(jetzt)
    return {
        "schema": "ci-downloads/1",
        "erzeugt": erzeugt,
        "erzeugt_von": "scripts/download_uebersicht.py",
        "abholer": abholer,
        "aussteht": aussteht,
        "pipeline": pipeline,
        "stand": {"erzeugt": erzeugt,
                  "abholer_ok": sum(1 for a in abholer if a["status"] == "OK"),
                  "abholer_alarm": sum(1 for a in abholer if a["status"] == "ALARM"),
                  "abholer_unbelegt": sum(1 for a in abholer if a["status"] == "unbelegt"),
                  "fehlt": len(fehlt_liste)},
        "fehlt": fehlt_liste,
        "gelesen": list(dict.fromkeys(gelesen)),
        "hinweise": {
            "server": "Serverzustand nur über die Mac-Abgleiche; was dort nicht steht, ist unbelegt (Entscheidung 12.12.).",
            "comtrade_timer": COMTRADE_TIMER[1],
            "schaetzung_tage": "Schätzung: offen ÷ Tageslimit, ohne Teilungen.",
            "naechste_pruefung": "Schätzung: Abrufdatum + Rhythmus der Auftragsliste.",
            "lizenz_status": "Nur Textabgleich der Auftragsliste, keine Prüfung.",
            "unbelegt": "Status unbelegt auch dann, wenn der letzte Lauf ohne OK/ENDE im Log steht (Feld alarme).",
        },
    }


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[1])
    ap.add_argument("--json", action="store_true",
                    help="JSON für das Download-Dashboard statt HTML (Standard: reports/uebersicht/JJJJ-MM-TT_HHMM_downloads.json)")
    ap.add_argument("--ausgabe", help="Zieldatei (Standard: reports/uebersicht/JJJJ-MM-TT_downloads.html bzw. .json)")
    args = ap.parse_args()
    jetzt = datetime.now(BERLIN)
    if args.ausgabe:
        ziel = Path(args.ausgabe)
    elif args.json:
        # Uhrzeit im Namen: mehrere Läufe am Tag überschreiben nichts, der Tagesabgleich nimmt die neueste.
        ziel = REPO_ROOT / "reports" / "uebersicht" / f"{jetzt:%Y-%m-%d_%H%M}_downloads.json"
    else:
        ziel = REPO_ROOT / "reports" / "uebersicht" / f"{jetzt:%Y-%m-%d}_downloads.html"
        if ziel.exists():
            ziel = ziel.with_name(f"{jetzt:%Y-%m-%d_%H%M}_downloads.html")
    ziel.parent.mkdir(parents=True, exist_ok=True)
    if ziel.exists():
        sys.exit(f"Abbruch: {ziel} gibt es schon, nicht überschrieben.")
    if args.json:
        ziel.write_text(json.dumps(daten(jetzt), ensure_ascii=False, indent=1), encoding="utf-8")
    else:
        ziel.write_text(baue(jetzt), encoding="utf-8")
    print(f"geschrieben: {ziel}")
    if FEHLT:
        print(f"{len(FEHLT)} erwartete Datei(en) fehlen, siehe Ausgabe und stderr.", file=sys.stderr)


if __name__ == "__main__":
    main()
