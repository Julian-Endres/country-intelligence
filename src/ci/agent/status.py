"""
Überblick über alle Läufe und was als Nächstes zu tun ist.

Aufruf aus der Repo-Wurzel (venv aktiv):
  python3 -m ci.agent.status          offene Läufe (noch nicht übertragen/erledigt/verworfen)
  python3 -m ci.agent.status --alle   alle Läufe
  python3 -m ci.agent.status <lauf>   Verlauf eines Laufs
  python3 -m ci.agent.status <lauf> --notion-offen "Notiz"
                                           Leitfaden geprüft, Notion-Seite steht noch aus
                                           (bleibt in der offenen Liste; holt auch einen
                                           irrtümlich erledigten Leitfaden-Lauf zurück)
  python3 -m ci.agent.status <lauf> --erledigt "Notiz" [--notion <url>]
                                           Lauf ohne SQL abschließen. Bei Leitfaden-Läufen
                                           Pflicht: --notion <url> der Datensatz-Seite und
                                           leitfaden_notion.md im Lauf-Ordner (30.11.2026)
  python3 -m ci.agent.status <lauf> --verwerfen "Grund"
                                           Lauf ablegen, ohne etwas zu übertragen
"""

import json
import re
import sys

from ci.agent.lib import decisions, runs

DONE = {"übertragen", "erledigt", "verworfen"}
NEXT = {
    "neu": "check.py",
    "geprüft": "review.py",
    "freigegeben": "apply.py",
}


def next_step(run_dir, s: str) -> str:
    has_sql = any(run_dir.glob("*.sql"))
    if not has_sql and s in ("neu", "geprüft"):
        if (run_dir / "leitfaden.md").exists():
            return "Leitfaden prüfen, dann --notion-offen oder nach Notion und --erledigt --notion <url>"
    if s == "notion offen":
        return "leitfaden_notion, Seite übertragen und neu abrufen, dann --erledigt \"…\" --notion <url>"
        return "nichts zu prüfen, mit --erledigt abschließen"
    nxt = NEXT.get(s)
    return f"python3 -m ci.agent.{nxt.removesuffix('.py')} {run_dir.name}" if nxt else ""


def counts(run_dir) -> str:
    p = run_dir / "pruefung.json"
    parts = []
    if p.exists():
        res = json.loads(p.read_text(encoding="utf-8"))
        c = {k: sum(r["anzahl"][k] for r in res) for k in ("OK", "ANSEHEN", "FEHLER")}
        parts.append(f"✅ {c['OK']}  ⚠️  {c['ANSEHEN']}  ❌ {c['FEHLER']}")
    rv = decisions.load(run_dir)
    if rv:
        e = [d["entscheidung"] for d in rv["entscheidungen"]]
        parts.append(f"j{e.count(decisions.J)} n{e.count(decisions.N)} k{e.count(decisions.K)}")
    st = runs.read_status(run_dir) or {}
    if any(str(v.get("notiz", "")).startswith("ABGEBROCHEN") for v in st.get("verlauf", [])):
        parts.append("⚠️ ABGEBROCHEN")      # #141: unvollständiger Lauf, vor review.py ansehen
    return "  ".join(parts)


def overview(show_all: bool) -> None:
    if not runs.RUNS_ROOT.exists():
        sys.exit("Noch keine Läufe.")
    rows = []
    for d in sorted(runs.RUNS_ROOT.iterdir()):
        if not d.is_dir():
            continue
        st = runs.read_status(d)
        if st is None:
            rows.append((d.name, "–", "", "kein Lauf-Ordner (keine status.json)"))
            continue
        s = st.get("status", "?")
        if show_all or s not in DONE:
            rows.append((d.name, s, counts(d), next_step(d, s)))
    if not rows:
        print("Keine offenen Läufe. (--alle zeigt alle)")
        return
    w = max(len(r[0]) for r in rows)
    print(f"{'Lauf':<{w}}  {'Status':<12} {'Zahlen':<26} Nächster Schritt")
    for name, s, c, nxt in rows:
        print(f"{name:<{w}}  {s:<12} {c:<26} {nxt}")


NOTION_URL = re.compile(r"^https://(app\.notion\.com|www\.notion\.so)/\S+$")


def mark_done(arg: str, notiz: str, notion_url: str | None = None) -> None:
    run_dir = runs.resolve_run(arg)
    st = runs.read_status(run_dir)
    if st is None:
        sys.exit("Kein Lauf-Ordner (keine status.json).")
    if any(run_dir.glob("*.sql")):
        sys.exit("Lauf enthält SQL-Vorschläge. Die laufen über review.py und apply.py, nicht über --erledigt.")
    if st.get("status") in DONE:
        sys.exit(f"Lauf ist schon „{st['status']}“.")
    if (run_dir / "leitfaden.md").exists():
        # Fall WHO/COLDAT/MARPOR 30.11.: „erledigt“ gesetzt, Seite nie übertragen
        if not notion_url:
            sys.exit("Leitfaden-Lauf: --notion <url> der Datensatz-Seite fehlt. Erst übertragen und "
                     "neu abrufen; nur geprüft, aber noch nicht in Notion: --notion-offen.")
        if not NOTION_URL.match(notion_url):
            sys.exit(f"Keine Notion-Adresse: {notion_url}")
        if not (run_dir / "leitfaden_notion.md").exists():
            sys.exit("leitfaden_notion.md fehlt: erst python3 -m ci.agent.helpers.leitfaden_notion "
                     f"{run_dir.name}, dann übertragen.")
    elif notion_url:
        sys.exit("--notion gilt nur für Leitfaden-Läufe.")
    runs.set_status(run_dir, "erledigt", f"{notiz} · Notion: {notion_url}" if notion_url else notiz)
    if notion_url:
        data = runs.read_status(run_dir)
        data["notion_url"] = notion_url
        runs.write_status(run_dir, data)
    print(f"{run_dir.name}: erledigt ({notiz})" + (f", Notion: {notion_url}" if notion_url else ""))


def mark_notion_open(arg: str, notiz: str) -> None:
    run_dir = runs.resolve_run(arg)
    st = runs.read_status(run_dir)
    if st is None:
        sys.exit("Kein Lauf-Ordner (keine status.json).")
    if not (run_dir / "leitfaden.md").exists():
        sys.exit("Kein Leitfaden-Lauf (keine leitfaden.md).")
    if any(run_dir.glob("*.sql")):
        sys.exit("Lauf enthält SQL-Vorschläge, dafür gilt review.py und apply.py.")
    s = st.get("status")
    if s not in ("neu", "geprüft", "erledigt"):
        sys.exit(f"Lauf ist „{s}“, --notion-offen geht nur aus neu, geprüft oder erledigt.")
    if s == "erledigt" and st.get("notion_url"):
        sys.exit(f"Lauf ist mit Notion-Seite erledigt ({st['notion_url']}), nicht zurückholen.")
    runs.set_status(run_dir, "notion offen", notiz)
    print(f"{run_dir.name}: notion offen ({notiz})")


def discard(arg: str, notiz: str) -> None:
    run_dir = runs.resolve_run(arg)
    st = runs.read_status(run_dir)
    if st is None:
        sys.exit("Kein Lauf-Ordner (keine status.json).")
    if st.get("status") in DONE:
        sys.exit(f"Lauf ist schon „{st['status']}“.")
    runs.set_status(run_dir, "verworfen", notiz)
    print(f"{run_dir.name}: verworfen ({notiz})")


def detail(arg: str) -> None:
    run_dir = runs.resolve_run(arg)
    st = runs.read_status(run_dir) or {}
    print(f"Lauf:    {run_dir.name}\nAgent:   {st.get('agent')}   Thema: {st.get('thema')}")
    print(f"Status:  {st.get('status')}   {counts(run_dir)}")
    if st.get("auftrag"):
        print(f"Auftrag: {st['auftrag'][:200]}")
    print("Verlauf:")
    for v in st.get("verlauf", []):
        print(f"  {v['zeit']}  {v['status']:<12} {v.get('notiz', '')}")
    print("Dateien: " + ", ".join(sorted(p.name for p in run_dir.iterdir())))


if __name__ == "__main__":
    args = sys.argv[1:]
    if not args:
        overview(False)
    elif args == ["--alle"]:
        overview(True)
    elif len(args) == 1:
        detail(args[0])
    elif len(args) == 3 and args[1] == "--erledigt" and args[2].strip():
        mark_done(args[0], args[2].strip())
    elif len(args) == 5 and args[1] == "--erledigt" and args[2].strip() and args[3] == "--notion":
        mark_done(args[0], args[2].strip(), args[4].strip())
    elif len(args) == 3 and args[1] == "--notion-offen" and args[2].strip():
        mark_notion_open(args[0], args[2].strip())
    elif len(args) == 3 and args[1] == "--verwerfen" and args[2].strip():
        discard(args[0], args[2].strip())
    else:
        sys.exit(__doc__)
