#!/usr/bin/env python3
"""Hook S Sessionstart (SessionStart, Matcher startup|clear|compact).
Gibt Claude zu Beginn den Stand mit: Git, letzter Tagesabschluss, Zeitkonto, letzter Abschluss-Check,
und den Leseplan. Liest nichts aus der DB, schreibt nichts. Ausgabe höchstens 9.000 Zeichen
(Claude Code kappt additionalContext bei 10.000)."""
import csv, datetime as dt, json, pathlib, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
GRENZE = 9000
TAG_H, WOCHE_H = 5.0, 20.0  # Konsolidierungsvertrag 13.-31.12.

def git(*args):
    r = subprocess.run(["git", "-C", str(ROOT), "--no-pager", *args], capture_output=True, text=True)
    return r.stdout.strip() if r.returncode == 0 else f"(git {' '.join(args)} fehlgeschlagen: {r.stderr.strip()[:120]})"

def teile():
    t = []
    kopf = git("log", "-1", "--format=%h %cs %s")
    offen = git("status", "--porcelain")
    zeilen = [z for z in offen.splitlines() if z.strip()]
    regel = [z[3:] for z in zeilen if any(n in z for n in ("CLAUDE.md", "ARBEITSREGELN", "ENTSCHEIDUNGEN", "KONTEXT_KURZ", "PIPELINE_STANDARD"))]
    ungepusht = git("rev-list", "--count", "@{u}..HEAD")
    t.append(f"## Repo\nLetzter Commit: {kopf}\nUncommittet: {len(zeilen)} Dateien" +
             (f", davon Regeldateien: {', '.join(regel)}" if regel else "") +
             f"\nNicht gepusht: {ungepusht} Commits")
    sitz = ROOT / "kontext" / "sitzungen"
    if sitz.is_dir():
        dateien = sorted(sitz.glob("*.md"), key=lambda p: p.stat().st_mtime, reverse=True)
        if dateien:
            text = dateien[0].read_text(encoding="utf-8")
            kurz = text.split("\n## ", 2)
            auszug = "\n## ".join(kurz[:2])[:2500]
            t.append(f"## Letzter Abschluss ({dateien[0].name}, Auszug)\n{auszug}")
        else:
            t.append("## Letzter Abschluss\nkontext/sitzungen/ ist leer (Befund).")
    else:
        t.append("## Letzter Abschluss\nkontext/ fehlt: vermutlich Cloud-Klon. Regeln können hinter dem Mac liegen, Stand in der Antwort nennen.")
    konto = ROOT / "reports" / "zeitkonto" / f"{dt.date.today():%Y-%m}.csv"
    if konto.exists():
        heute = dt.date.today(); montag = heute - dt.timedelta(days=heute.weekday())
        tag = woche = 0.0
        with konto.open(encoding="utf-8") as f:
            for z in csv.DictReader(f):
                d = dt.date.fromisoformat(z["datum"]); m = float(z["aktiv_min"]) / 60
                woche += m if d >= montag else 0
                tag += m if d == heute else 0
        t.append(f"## Zeitkonto (Claude-Code-Sitzungen, aktive Zeit, Schätzung)\nHeute {tag:.1f} von {TAG_H:.0f} h · Woche {woche:.1f} von {WOCHE_H:.0f} h")
    else:
        t.append(f"## Zeitkonto\nNoch keine Datei {konto.relative_to(ROOT)} (Befund, kein Fehler beim ersten Start).")
    check = ROOT / "reports" / "zeitkonto" / "letzter_check.txt"
    if check.exists():
        t.append("## Hinweise aus dem letzten Sessionende\n" + check.read_text(encoding="utf-8")[:1500])
    t.append("## Leseplan\nCLAUDE.md ist geladen. Jetzt docs/KONTEXT_KURZ.md lesen; ARBEITSREGELN.md nur die Abschnitte laut Tabelle dort; ENTSCHEIDUNGEN.md nur per grep.")
    return t

def main():
    try:
        text = "\n\n".join(teile())
    except Exception as fehler:
        text = f"Sessionstart-Hook fehlgeschlagen: {fehler}. Stand bitte selbst per git status und neuester Sitzungsdatei prüfen."
    if len(text) > GRENZE:
        text = text[:GRENZE] + "\n(gekürzt auf 9.000 Zeichen)"
    print(json.dumps({"hookSpecificOutput": {"hookEventName": "SessionStart", "additionalContext": text}}, ensure_ascii=False))
    return 0

if __name__ == "__main__":
    sys.exit(main())
