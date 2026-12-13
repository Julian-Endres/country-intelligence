#!/usr/bin/env python3
"""Hook E Sessionende (SessionEnd). Claude sieht die Ausgabe nicht mehr, deshalb schreibt der Hook
zwei Dateien, die der Sessionstart-Hook beim nächsten Mal zeigt:
1. reports/zeitkonto/JJJJ-MM.csv: eine Zeile je Session (aktive Minuten = Summe der Abstände
   unter 15 min im Protokoll, Schätzung).
2. reports/zeitkonto/letzter_check.txt: Wurden heute Dateien geändert, ohne dass
   docs/ENTSCHEIDUNGEN.md heute geändert wurde? Ist KONTEXT_KURZ.md aktuell?
Auf dem Mac zusätzlich eine Mitteilung, wenn etwas offen ist. Schreibt nie in Regeldateien."""
import csv, datetime as dt, json, pathlib, platform, subprocess, sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
ZIEL = ROOT / "reports" / "zeitkonto"
PAUSE_MIN = 15

def aktive_minuten(pfad):
    zeiten = []
    unlesbar = 0
    with open(pfad, encoding="utf-8") as f:
        for z in f:
            try:
                ts = json.loads(z).get("timestamp")
            except json.JSONDecodeError:
                unlesbar += 1  # nicht still überspringen: die Zahl steht im Check (Grundsatz 7)
                continue
            if ts:
                zeiten.append(dt.datetime.fromisoformat(ts.replace("Z", "+00:00")))
    zeiten.sort()
    summe = sum(min((b - a).total_seconds() / 60, PAUSE_MIN) for a, b in zip(zeiten, zeiten[1:])
                if (b - a).total_seconds() / 60 < PAUSE_MIN)
    return (zeiten[0] if zeiten else None), round(summe, 1), unlesbar

def git(*args):
    r = subprocess.run(["git", "-C", str(ROOT), "--no-pager", *args], capture_output=True, text=True)
    return r.stdout

def main():
    daten = json.load(sys.stdin)
    ZIEL.mkdir(parents=True, exist_ok=True)
    start, minuten, unlesbar = aktive_minuten(daten["transcript_path"])
    konto = ZIEL / f"{dt.date.today():%Y-%m}.csv"
    neu = not konto.exists()
    with konto.open("a", encoding="utf-8", newline="") as f:
        w = csv.writer(f)
        if neu:
            w.writerow(["datum", "session_id", "start", "ende", "aktiv_min", "grund", "ort"])
        w.writerow([dt.date.today().isoformat(), daten.get("session_id"), start.isoformat() if start else "",
                    dt.datetime.now().astimezone().isoformat(timespec="minutes"), minuten,
                    daten.get("reason"), platform.system()])
    heute = dt.date.today().isoformat()
    geaendert = [z[3:] for z in git("status", "--porcelain").splitlines() if z.strip()]
    commits_heute = git("log", f"--since={heute} 00:00", "--name-only", "--format=").split()
    alle = set(geaendert) | set(commits_heute)
    ents = any("ENTSCHEIDUNGEN.md" in p for p in alle)
    zeilen = [f"Stand {dt.datetime.now():%d.%m. %H:%M}: {len(alle)} Dateien heute geändert oder committet."]
    if unlesbar:
        zeilen.append(f"Zeitkonto: {unlesbar} Protokollzeilen nicht lesbar und nicht gezählt.")
    if not start:
        zeilen.append("Zeitkonto: keine Zeitstempel im Protokoll gefunden, aktiv_min ist 0 (Befund).")
    if alle and not ents:
        zeilen.append("ENTSCHEIDUNGEN.md heute NICHT geändert. Wurde heute etwas beschlossen? Dann eintragen (Regel: am selben Tag).")
    kk = subprocess.run([sys.executable, str(ROOT / "scripts" / "kontext_kurz.py"), "--pruefen"],
                        capture_output=True, text=True, cwd=ROOT)
    if kk.returncode != 0:
        zeilen.append("KONTEXT_KURZ.md veraltet oder Prüfung fehlgeschlagen: " + (kk.stdout + kk.stderr).strip()[:200])
    (ZIEL / "letzter_check.txt").write_text("\n".join(zeilen) + "\n", encoding="utf-8")
    if len(zeilen) > 1:
        if platform.system() == "Darwin":
            subprocess.run(["osascript", "-e", f'display notification "{zeilen[1][:120].replace(chr(34), chr(39))}" with title "CI Sessionende"'])
        else:
            print("Sessionende: Mitteilung nur auf dem Mac; Hinweis steht in letzter_check.txt.", file=sys.stderr)
    return 0

if __name__ == "__main__":
    sys.exit(main())
