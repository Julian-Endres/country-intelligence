"""Token-Verbrauch je Arbeitsschritt aus den lokalen Claude-Code-Sitzungsdateien als CSV.

Aufruf (Shell, Repo-Wurzel, kein venv nötig, nur Standardbibliothek):
    python3 scripts/token_abzug.py --von 2026-11-24
    python3 scripts/token_abzug.py --von 2026-11-24 --bis 2026-11-30 --projekt country-intelligence

Liest nur ~/.claude/projects/**/*.jsonl (Claude Code schreibt dort jede Session mit) und schreibt zwei Dateien:
    reports/JJJJ-MM-TT_token_schritte.csv   eine Zeile je API-Aufruf (= Arbeitsschritt)
    reports/JJJJ-MM-TT_token_muster.csv     Stichprobe: teuerste Schritte, Wiederholungen, große Ergebnisse,
                                            Kontextsprünge, Opus bei reiner Lesearbeit
    reports/JJJJ-MM-TT_token_fenster.csv    je 5-Stunden-Fenster × Modell × Befehlsart: Schritte, USD, Anteil am
                                            Fenster, Modellregel aus CLAUDE.md, Kosten zum Regelmodell
    reports/JJJJ-MM-TT_token_threads.csv    je session_id (= Thread, Nebenzweige eingerechnet): Schritte, USD,
                                            größter Kontext, Opus-Anteil, Titel aus der App-Liste, falls vorhanden
Vorhandene Dateien werden nicht überschrieben (außer mit --ueberschreiben).

Automatisch (launchd, täglich 12:00, scripts/launchd/de.julian.ci-token-abzug.plist):
    python3 scripts/token_abzug.py --tageweise --ziel reports/verbrauch
schreibt je fehlendem Tag bis gestern eigene Dateien JJJJ-MM-TT_token_*.csv nach reports/verbrauch/.
Die Thread-Datei zählt dann nur die Schritte dieses Tages; eine Summe je Thread über mehrere Tage liefert ein Lauf
mit --von/--bis (Spalten erster_schritt/letzter_schritt zeigen, ob ein Thread über die Grenze reicht).

Grenzen: Nur was lokal auf diesem Rechner lief. claude.ai-Chats und Cloud-Sessions fehlen, obwohl sie vom selben
Pro-Kontingent ziehen. usd_rechnerisch = Tokens × Listenpreis, kein Abo-Verbrauch (ARBEITSREGELN Abschnitt 13).
Ein leeres Ergebnis bricht mit Exit 1 ab.
"""
import argparse
import csv
import json
import sys
from collections import Counter, defaultdict
from datetime import date, datetime, timedelta
from pathlib import Path

REPO_ROOT = Path(__file__).resolve().parent.parent

# Listenpreise USD je 1 Mio. Tokens: (input, output, cache_read). Cache-Schreiben = 1,25 × input (5 min) bzw.
# 2 × input (1 h). Quelle: Anthropic-Preisliste laut claude-api-Skill, Stand 03.11.2026, abgerufen 01.12.2026.
# Unbekanntes Modell → usd leer und Warnung am Ende, keine Schätzung.
PREISE = {
    "claude-opus-5-5":   (4.00, 20.00, 0.20),
    "claude-opus-5":     (5.00, 25.00, 0.50),
    "claude-opus-4-8":   (5.00, 25.00, 0.50),
    "claude-opus-4-7":   (5.00, 25.00, 0.50),
    "claude-opus-4-6":   (5.00, 25.00, 0.50),
    "claude-sonnet-5-5": (2.00, 10.00, 0.10),
    "claude-sonnet-5":   (2.00, 10.00, 0.20),
    "claude-sonnet-4-6": (3.00, 15.00, 0.30),
    "claude-haiku-5-5":  (0.10, 0.50, 0.01),   # cache_read als Regelfall 0,1 × input (nicht einzeln belegt); gilt bis 100K Prompt-Tokens, darüber 0,50/2,50 (siehe preis())
    "claude-haiku-4-5":  (1.00, 5.00, 0.10),
}
LESEWERKZEUGE = {"Read", "Grep", "Glob", "LS", "NotebookRead"}
WIEDERHOLT_AB = 3
# Titel-Zeilen in den jsonl-Dateien (Zeilentypen laut Log 02.12.: custom-title 29, ai-title 1666, summary 0).
# Vorrang: vom Menschen oder Projekt gesetzter Titel vor KI-Titel vor alter summary-Zeile; je Art gilt der letzte.
TITEL_ARTEN = ("custom-title", "ai-title", "summary")
FENSTER_STUNDEN = 5   # Pro-Kontingent: Fenster beginnt zur vollen Stunde des ersten Schritts (wie ccusage)

# Befehlsart je Werkzeug. Hat ein Schritt mehrere, gilt die erste Art in dieser Reihenfolge.
ARTEN = ["notion", "db", "schreiben", "shell", "lesen", "agent", "kommunikation", "werkzeug_laden", "sonstiges"]
# Modellregel aus CLAUDE.md, Abschnitt „Modell nach Aufgabe“ (Stand 29.11.): Sonnet für Code, SQL, Doku, Notion;
# Opus nur für schwere Entscheidungen. Ein Schritt ohne Werkzeug (reine Antwort) kann eine Entscheidung sein.
REGELMODELL = "claude-sonnet-5-5"
OPUS_ERLAUBT = {"antwort"}


def art_von(name):
    n = name.lower()
    if "notion" in n:
        return "notion"
    if n in ("mcp__ci__sql_query",) or "sql" in n:
        return "db"
    if name in ("Edit", "Write", "MultiEdit", "NotebookEdit") or n.endswith("write_output"):
        return "schreiben"
    if name == "Bash":
        return "shell"
    if name in LESEWERKZEUGE or name in ("WebFetch", "WebSearch") or n.endswith(("read_text", "search_text")):
        return "lesen"
    if name in ("Task", "Agent"):
        return "agent"
    if "hearthbot" in n or "send_message" in n or name == "SendUserFile":
        return "kommunikation"
    if name in ("ToolSearch", "Skill"):
        return "werkzeug_laden"
    return "sonstiges"


def art_schritt(werkzeug):
    if not werkzeug:
        return "antwort"
    arten = {art_von(n) for n in werkzeug.split("+")}
    return next(a for a in ARTEN if a in arten)


def modell_basis(m):
    """'claude-sonnet-5-5[1m]' oder mit Datumssuffix → Schlüssel in PREISE, sonst None."""
    m = (m or "").split("[")[0]
    for k in sorted(PREISE, key=len, reverse=True):
        if m == k or m.startswith(k + "-2"):
            return k
    return None


def preis(modell, z):
    k = modell_basis(modell)
    if k is None:
        return None
    pin, pout, pread = PREISE[k]
    if k == "claude-haiku-5-5" and z["input"] + z["cache_write_5m"] + z["cache_write_1h"] + z["cache_read"] > 100_000:
        pin, pout, pread = 0.50, 2.50, 0.05
    usd = (z["input"] * pin + z["output"] * pout + z["cache_read"] * pread
           + z["cache_write_5m"] * pin * 1.25 + z["cache_write_1h"] * pin * 2.0) / 1e6
    return round(usd, 6)


def kurz(s, n=120):
    s = " ".join(str(s).split())
    return s if len(s) <= n else s[: n - 1] + "…"


def ziel_von(name, inp):
    if not isinstance(inp, dict):
        return ""
    for key in ("file_path", "notebook_path", "command", "url", "pattern", "query", "description", "id", "path"):
        if inp.get(key):
            extra = f" ({inp['path']})" if key == "pattern" and inp.get("path") else ""
            return kurz(f"{inp[key]}{extra}")
    for v in inp.values():
        if isinstance(v, str) and v:
            return kurz(v)
    return ""


def ergebnis_zeichen(inhalt):
    if isinstance(inhalt, str):
        return len(inhalt)
    if isinstance(inhalt, list):
        return sum(len(b.get("text", "")) if isinstance(b, dict) else len(str(b)) for b in inhalt)
    return len(json.dumps(inhalt)) if inhalt is not None else 0


def titel_feld(d):
    """Text einer Titel-Zeile: erstes nichtleeres Textfeld, dessen Name 'title' oder 'summary' enthält."""
    for k, v in d.items():
        if k != "type" and isinstance(v, str) and v.strip() and ("title" in k.lower() or k == "summary"):
            return v
    return None


def lies_datei(pfad, stat, titel_app=None):
    """Gibt (aufrufe, titel, ergebnisgroessen) einer jsonl-Datei zurück. Zählt alles Verworfene in stat.
    titel_app (dict, optional) sammelt je session_id und Titel-Art den letzten Titel für die Thread-Datei."""
    aufrufe = {}          # (message.id, requestId) → Aufruf
    ergebnis = {}         # tool_use_id → Zeichen
    titel_summary, titel_erste = None, None
    with open(pfad, encoding="utf-8") as f:
        for nr, zeile in enumerate(f, 1):
            stat["zeilen"] += 1
            try:
                d = json.loads(zeile)
            except json.JSONDecodeError as e:
                stat["json_fehler"] += 1
                stat["json_fehler_orte"].append(f"{pfad.name}:{nr} ({e.msg})")
                continue
            typ = d.get("type")
            stat["typen"][typ] += 1
            if typ == "summary" and d.get("summary") and titel_summary is None:
                titel_summary = d["summary"]
            if titel_app is not None and typ in TITEL_ARTEN:
                t = titel_feld(d)
                if t is None:
                    stat["titel_ohne_text"] += 1
                else:
                    titel_app.setdefault(d.get("sessionId") or pfad.stem, {})[typ] = t
            msg = d.get("message") if isinstance(d.get("message"), dict) else {}
            if typ == "user":
                inhalt = msg.get("content")
                if isinstance(inhalt, str) and titel_erste is None and not inhalt.lstrip().startswith("<"):
                    titel_erste = inhalt
                if isinstance(inhalt, list):
                    for b in inhalt:
                        if isinstance(b, dict) and b.get("type") == "tool_result":
                            ergebnis[b.get("tool_use_id")] = ergebnis_zeichen(b.get("content"))
                        elif isinstance(b, dict) and b.get("type") == "text" and titel_erste is None \
                                and not b.get("text", "").lstrip().startswith("<"):
                            titel_erste = b.get("text")
                continue
            if typ != "assistant":
                continue
            u = msg.get("usage")
            if not isinstance(u, dict):
                stat["assistant_ohne_usage"] += 1
                continue
            stat["usage_felder"].update(u.keys())
            modell = msg.get("model", "")
            if modell == "<synthetic>":
                stat["synthetisch"] += 1
                continue
            schluessel = (msg.get("id"), d.get("requestId"))
            if schluessel == (None, None):
                schluessel = ("zeile", f"{pfad}:{nr}")
                stat["ohne_id"] += 1
            cc = u.get("cache_creation") if isinstance(u.get("cache_creation"), dict) else None
            cw_gesamt = u.get("cache_creation_input_tokens") or 0
            cw1h = (cc or {}).get("ephemeral_1h_input_tokens") or 0
            werte = {"input": u.get("input_tokens") or 0, "output": u.get("output_tokens") or 0,
                     "cache_write_5m": max(cw_gesamt - cw1h, 0), "cache_write_1h": cw1h,
                     "cache_read": u.get("cache_read_input_tokens") or 0}
            a = aufrufe.get(schluessel)
            if a is None:
                a = aufrufe[schluessel] = {"zeit": d.get("timestamp", ""), "session_id": d.get("sessionId", ""),
                                           "nebenzweig": bool(d.get("isSidechain")), "modell": modell,
                                           "werkzeuge": [], **werte}
            else:
                stat["doppelzeilen"] += 1
                for k, v in werte.items():
                    a[k] = max(a[k], v)
            for b in msg.get("content") or []:
                if isinstance(b, dict) and b.get("type") == "tool_use":
                    a["werkzeuge"].append((b.get("id"), b.get("name", ""), ziel_von(b.get("name"), b.get("input"))))
    titel = kurz(titel_summary or titel_erste or "", 80)
    return list(aufrufe.values()), titel, ergebnis


def lokal(zeit):
    try:
        return datetime.fromisoformat(zeit.replace("Z", "+00:00")).astimezone()
    except ValueError:
        return None


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--von", help="erstes Datum JJJJ-MM-TT (Ortszeit); Pflicht ohne --tageweise")
    ap.add_argument("--bis", help="letztes Datum JJJJ-MM-TT, Standard heute (mit --tageweise: gestern)")
    ap.add_argument("--tageweise", action="store_true",
                    help="je Tag eigene Dateien; ohne --von ab dem Tag nach der letzten vorhandenen Datei, "
                         "höchstens 30 Tage zurück (so lange hält Claude Code die Sitzungsdateien); für launchd")
    ap.add_argument("--projekt", help="nur Projektordner, deren Name diesen Text enthält")
    ap.add_argument("--quelle", default=str(Path.home() / ".claude" / "projects"))
    ap.add_argument("--ziel", default=str(REPO_ROOT / "reports"))
    ap.add_argument("--top", type=int, default=20, help="Zeilen je Muster, Standard 20")
    ap.add_argument("--ueberschreiben", action="store_true")
    arg = ap.parse_args()
    quelle, ziel = Path(arg.quelle).expanduser(), Path(arg.ziel)
    if not ziel.is_absolute():
        ziel = REPO_ROOT / ziel   # launchd startet nicht im Repo
    gestern = date.today() - timedelta(days=1)
    if arg.tageweise:
        bis = date.fromisoformat(arg.bis) if arg.bis else gestern
        if arg.von:
            von = date.fromisoformat(arg.von)
        else:
            tage = sorted(p.name[:10] for p in ziel.glob("*_token_schritte.csv")) if ziel.is_dir() else []
            von = max(date.fromisoformat(tage[-1]) + timedelta(days=1) if tage else date.min, gestern - timedelta(days=29))
        if von > bis:
            print(f"Nichts zu tun: alle Tage bis {bis} sind schon ausgewertet.")
            return
    elif not arg.von:
        sys.exit("--von fehlt (oder --tageweise nutzen).")
    else:
        von = date.fromisoformat(arg.von)
        bis = date.fromisoformat(arg.bis) if arg.bis else date.today()
    if not quelle.is_dir():
        sys.exit(f"Quelle fehlt: {quelle}")

    stat = {"zeilen": 0, "json_fehler": 0, "json_fehler_orte": [], "typen": Counter(), "assistant_ohne_usage": 0,
            "synthetisch": 0, "ohne_id": 0, "doppelzeilen": 0, "usage_felder": Counter(),
            "ausserhalb_zeitraum": 0, "ohne_zeit": 0, "titel_ohne_text": 0}
    dateien = sorted(p for p in quelle.rglob("*.jsonl")
                     if not arg.projekt or arg.projekt in p.relative_to(quelle).parts[0])
    zeilen, unbekannt, titel_app = [], Counter(), {}
    for pfad in dateien:
        aufrufe, titel, ergebnis = lies_datei(pfad, stat, titel_app)
        projekt = pfad.relative_to(quelle).parts[0]
        aufrufe.sort(key=lambda a: a["zeit"])
        vorher = {}
        for a in aufrufe:
            t = lokal(a["zeit"])
            if t is None:
                stat["ohne_zeit"] += 1
                continue
            kontext = a["input"] + a["cache_write_5m"] + a["cache_write_1h"] + a["cache_read"]
            sprung_schl = (a["session_id"], a["nebenzweig"])
            sprung = kontext - vorher[sprung_schl] if sprung_schl in vorher else 0
            vorher[sprung_schl] = kontext
            if not von <= t.date() <= bis:
                stat["ausserhalb_zeitraum"] += 1
                continue
            usd = preis(a["modell"], a)
            if usd is None:
                unbekannt[a["modell"]] += 1
            w = a["werkzeuge"]
            zeilen.append({
                "zeit": t.strftime("%Y-%m-%d %H:%M:%S"), "datum": t.date().isoformat(),
                "session_id": a["session_id"], "projekt": projekt, "titel": titel,
                "nebenzweig": "ja" if a["nebenzweig"] else "nein", "modell": a["modell"],
                "input": a["input"], "output": a["output"], "cache_write_5m": a["cache_write_5m"],
                "cache_write_1h": a["cache_write_1h"], "cache_read": a["cache_read"],
                "kontext_gesamt": kontext, "kontext_sprung": sprung,
                "usd_rechnerisch": "" if usd is None else usd,
                "werkzeug": "+".join(n for _, n, _ in w), "ziel": " | ".join(z for _, _, z in w if z)[:240],
                "antwort_zeichen": sum(ergebnis.get(i, 0) for i, _, _ in w),
            })

    print(f"Quelle {quelle}: {len(dateien)} Dateien, {stat['zeilen']} Zeilen, Zeitraum {von} bis {bis}")
    print(f"Zeilentypen: {dict(stat['typen'].most_common())}")
    print(f"usage-Felder gesehen: {sorted(stat['usage_felder'])}")
    print(f"Verworfen: {stat['json_fehler']} JSON-Fehler, {stat['assistant_ohne_usage']} assistant ohne usage, "
          f"{stat['synthetisch']} <synthetic>, {stat['ohne_zeit']} ohne Zeitstempel, "
          f"{stat['ausserhalb_zeitraum']} außerhalb des Zeitraums; {stat['doppelzeilen']} Doppelzeilen "
          f"zusammengefasst, {stat['ohne_id']} Aufrufe ohne message.id/requestId")
    print(f"Titel-Zeilen: {sum(len(v) for v in titel_app.values())} Titel für {len(titel_app)} Sessions, "
          f"{stat['titel_ohne_text']} Titel-Zeilen ohne Text")
    for o in stat["json_fehler_orte"][:10]:
        print(f"  JSON-Fehler: {o}", file=sys.stderr)
    if unbekannt:
        print(f"WARNUNG: Modelle ohne Preis (usd leer): {dict(unbekannt)}. PREISE im Skript ergänzen.",
              file=sys.stderr)
    if not dateien:
        sys.exit(f"Keine Sitzungsdateien unter {quelle}. Das ist ein Befund, kein Erfolg.")
    if arg.tageweise:
        vorhanden = {p.name[:10] for p in ziel.glob("*_token_schritte.csv")} if ziel.is_dir() else set()
        tag = von
        while tag <= bis:
            stempel = tag.isoformat()
            teil = [z for z in zeilen if z["datum"] == stempel]
            if stempel in vorhanden:
                print(f"{stempel}: schon vorhanden, übersprungen")
            elif not teil:
                print(f"{stempel}: kein lokaler Verbrauch (0 Schritte), keine Datei geschrieben")
            else:
                print(f"\n== {stempel} ==")
                schreibe(teil, ziel, stempel, arg.top, arg.ueberschreiben, titel_app)
            tag += timedelta(days=1)
        return
    if not zeilen:
        sys.exit("Leeres Ergebnis: keine Aufrufe im Zeitraum. Das ist ein Befund, kein Erfolg (Quelle, Filter prüfen).")
    schreibe(zeilen, ziel, date.today().isoformat(), arg.top, arg.ueberschreiben, titel_app)


def thread_zeilen(zeilen, titel_app=None):
    """Summe je session_id aus Schritt-Zeilen (wie in _token_schritte.csv), teuerste zuerst.
    Funktioniert auch mit Zeilen aus csv.DictReader (Zahlen als Text). Nebenzweige (Subagenten) zählen zum Thread,
    der größte Kontext nur aus dem Hauptzweig (der Kontext, den der Thread selbst bei jedem Schritt neu liest)."""
    titel_app = titel_app or {}
    je = {}
    for z in zeilen:
        g = je.get(z["session_id"])
        if g is None:
            g = je[z["session_id"]] = {"projekt": z["projekt"], "titel_alt": z["titel"], "zeiten": [], "schritte": 0,
                                       "neben": 0, "modelle": Counter(), "usd": 0.0, "usd_opus": 0.0,
                                       "opus_schritte": 0, "ohne_preis": 0, "kmax": 0, "ksum": 0, "kn": 0, "output": 0}
        u = float(z["usd_rechnerisch"]) if z["usd_rechnerisch"] not in ("", None) else None
        k = int(z["kontext_gesamt"])
        g["zeiten"].append(z["zeit"])
        g["schritte"] += 1
        g["modelle"][z["modell"]] += 1
        g["output"] += int(z["output"])
        if u is None:
            g["ohne_preis"] += 1
        else:
            g["usd"] += u
            if "opus" in z["modell"]:
                g["usd_opus"] += u
        if "opus" in z["modell"]:
            g["opus_schritte"] += 1
        if z["nebenzweig"] == "ja":
            g["neben"] += 1
        else:
            g["kmax"] = max(g["kmax"], k)
            g["ksum"] += k
            g["kn"] += 1
    aus = []
    for sid, g in je.items():
        t = titel_app.get(sid, {})
        art = next((a for a in TITEL_ARTEN if t.get(a)), None)
        titel, quelle = (t[art], art) if art else (g["titel_alt"], "erste_nachricht" if g["titel_alt"] else "leer")
        aus.append({
            "session_id": sid, "projekt": g["projekt"], "titel": kurz(titel, 80), "titel_quelle": quelle,
            "erster_schritt": min(g["zeiten"]), "letzter_schritt": max(g["zeiten"]),
            "schritte": g["schritte"], "schritte_nebenzweig": g["neben"],
            "modelle": " + ".join(f"{m}:{n}" for m, n in g["modelle"].most_common()),
            "usd_rechnerisch": round(g["usd"], 4),
            "usd_je_schritt": round(g["usd"] / g["schritte"], 4),
            "opus_anteil_usd_pct": round(100 * g["usd_opus"] / g["usd"], 1) if g["usd"] else 0.0,
            "opus_schritte": g["opus_schritte"],
            "kontext_max": g["kmax"], "kontext_mittel": round(g["ksum"] / g["kn"]) if g["kn"] else 0,
            "output_summe": g["output"], "schritte_ohne_preis": g["ohne_preis"],
        })
    aus.sort(key=lambda r: r["usd_rechnerisch"], reverse=True)
    return aus


def schreibe(zeilen, ziel, stempel, top, ueberschreiben, titel_app=None):
    """Schreibt Schritte-, Muster-, Fenster- und Thread-CSV mit dem Datumsstempel `stempel`."""
    datei_schritte = ziel / f"{stempel}_token_schritte.csv"
    datei_muster = ziel / f"{stempel}_token_muster.csv"
    datei_fenster = ziel / f"{stempel}_token_fenster.csv"
    datei_threads = ziel / f"{stempel}_token_threads.csv"
    for p in (datei_schritte, datei_muster, datei_fenster, datei_threads):
        if p.exists() and not ueberschreiben:
            sys.exit(f"{p} gibt es schon. Mit --ueberschreiben neu schreiben.")
    ziel.mkdir(parents=True, exist_ok=True)
    with open(datei_schritte, "w", newline="", encoding="utf-8") as f:
        wr = csv.DictWriter(f, fieldnames=list(zeilen[0]))
        wr.writeheader()
        wr.writerows(zeilen)

    def usd(z):
        return z["usd_rechnerisch"] or 0.0

    muster = []
    def neu(art, rang, z, wert, einheit, betrag):
        muster.append({"muster": art, "rang": rang, "session_id": z["session_id"], "titel": z["titel"],
                       "zeit": z["zeit"], "modell": z["modell"], "werkzeug": z["werkzeug"], "ziel": z["ziel"],
                       "wert": wert, "einheit": einheit, "usd_rechnerisch": round(betrag, 4)})

    for i, z in enumerate(sorted(zeilen, key=usd, reverse=True)[: top], 1):
        neu("1_teuerste_schritte", i, z, z["kontext_gesamt"] + z["output"], "tokens", usd(z))
    gruppen = defaultdict(list)
    for z in zeilen:
        if z["ziel"]:
            gruppen[(z["session_id"], z["werkzeug"], z["ziel"])].append(z)
    wdh = sorted((g for g in gruppen.values() if len(g) >= WIEDERHOLT_AB),
                 key=lambda g: sum(map(usd, g)), reverse=True)
    for i, g in enumerate(wdh[: top], 1):
        neu("2_wiederholt_gleiches_ziel", i, g[0], len(g), "mal", sum(map(usd, g)))
    for i, z in enumerate(sorted(zeilen, key=lambda z: z["antwort_zeichen"], reverse=True)[: top], 1):
        if z["antwort_zeichen"]:
            neu("3_grosse_ergebnisse", i, z, z["antwort_zeichen"], "zeichen", usd(z))
    for i, z in enumerate(sorted(zeilen, key=lambda z: z["kontext_sprung"], reverse=True)[: top], 1):
        if z["kontext_sprung"] > 0:
            neu("4_kontextsprung_davor", i, z, z["kontext_sprung"], "tokens", usd(z))
    opus = defaultdict(list)
    for z in zeilen:
        teile = set(z["werkzeug"].split("+")) if z["werkzeug"] else set()
        if "opus" in z["modell"] and teile and teile <= LESEWERKZEUGE:
            opus[z["session_id"]].append(z)
    for i, g in enumerate(sorted(opus.values(), key=lambda g: sum(map(usd, g)), reverse=True)[: top], 1):
        neu("5_opus_nur_lesen_hinweis", i, g[0], len(g), "schritte", sum(map(usd, g)))
    with open(datei_muster, "w", newline="", encoding="utf-8") as f:
        wr = csv.DictWriter(f, fieldnames=list(muster[0]) if muster else ["muster"])
        wr.writeheader()
        wr.writerows(muster)

    # 5-Stunden-Fenster × Modell × Befehlsart
    fenster, gruppe = [], defaultdict(lambda: {"schritte": 0, "usd": 0.0, "regel_usd": 0.0, "kontext": 0, "output": 0})
    for z in sorted(zeilen, key=lambda z: z["zeit"]):
        t = datetime.strptime(z["zeit"], "%Y-%m-%d %H:%M:%S")
        if not fenster or t >= fenster[-1][1]:
            s = t.replace(minute=0, second=0)
            fenster.append((s, s + timedelta(hours=FENSTER_STUNDEN)))
        art = art_schritt(z["werkzeug"])
        g = gruppe[(fenster[-1], z["modell"], art)]
        g["schritte"] += 1
        g["usd"] += usd(z)
        g["kontext"] += z["kontext_gesamt"]
        g["output"] += z["output"]
        regel = preis(REGELMODELL, z) if "opus" in z["modell"] and art not in OPUS_ERLAUBT else usd(z)
        g["regel_usd"] += regel if regel is not None else usd(z)
    je_fenster = defaultdict(float)
    for (f_, _, _), g in gruppe.items():
        je_fenster[f_] += g["usd"]
    fzeilen = []
    for (f_, modell, art), g in sorted(gruppe.items(), key=lambda x: (x[0][0][0], -x[1]["usd"])):
        abw = "opus" in modell and art not in OPUS_ERLAUBT
        fzeilen.append({
            "fenster_start": f_[0].strftime("%Y-%m-%d %H:%M"), "fenster_ende": f_[1].strftime("%Y-%m-%d %H:%M"),
            "modell": modell, "befehlsart": art, "schritte": g["schritte"], "usd_rechnerisch": round(g["usd"], 4),
            "anteil_fenster_pct": round(100 * g["usd"] / je_fenster[f_], 1) if je_fenster[f_] else 0.0,
            "kontext_mittel": round(g["kontext"] / g["schritte"]), "output_summe": g["output"],
            "regel_claude_md": "opus erlaubt (Entscheidung)" if art in OPUS_ERLAUBT else "sonnet",
            "abweichung": "ja" if abw else "nein",
            "usd_bei_regelmodell": round(g["regel_usd"], 4), "differenz_usd": round(g["usd"] - g["regel_usd"], 4),
        })
    with open(datei_fenster, "w", newline="", encoding="utf-8") as f:
        wr = csv.DictWriter(f, fieldnames=list(fzeilen[0]))
        wr.writeheader()
        wr.writerows(fzeilen)

    tzeilen = thread_zeilen(zeilen, titel_app)
    with open(datei_threads, "w", newline="", encoding="utf-8") as f:
        wr = csv.DictWriter(f, fieldnames=list(tzeilen[0]))
        wr.writeheader()
        wr.writerows(tzeilen)

    print(f"\nGeschrieben: {datei_schritte} ({len(zeilen)} Schritte), {datei_muster} ({len(muster)} Zeilen), "
          f"{datei_fenster} ({len(fenster)} Fenster, {len(fzeilen)} Zeilen), {datei_threads} ({len(tzeilen)} Threads)")
    quellen = Counter(r["titel_quelle"] for r in tzeilen)
    print(f"Kontrolle Threads: Summe usd {sum(r['usd_rechnerisch'] for r in tzeilen):.2f}, "
          f"Schritte {sum(r['schritte'] for r in tzeilen)}, Titel-Quelle {dict(quellen.most_common())}")
    print(f"Kontrolle Fenster: Summe usd {sum(r['usd_rechnerisch'] for r in fzeilen):.2f}, "
          f"davon Abweichung von der Modellregel {sum(r['usd_rechnerisch'] for r in fzeilen if r['abweichung'] == 'ja'):.2f}, "
          f"Differenz zum Regelmodell {sum(r['differenz_usd'] for r in fzeilen):.2f} (Schätzung: gleiche Tokens angenommen)")
    print("Kontrollzahlen je Modell (Schritte, Output-Tokens, usd_rechnerisch):")
    je = defaultdict(lambda: [0, 0, 0.0])
    for z in zeilen:
        je[z["modell"]][0] += 1
        je[z["modell"]][1] += z["output"]
        je[z["modell"]][2] += usd(z)
    for m, (n, o, u) in sorted(je.items(), key=lambda x: -x[1][2]):
        print(f"  {m:28} {n:7} {o:12} {u:10.2f}")
    print(f"  {'Summe':28} {len(zeilen):7} {sum(v[1] for v in je.values()):12} {sum(v[2] for v in je.values()):10.2f}")


if __name__ == "__main__":
    main()
