#!/usr/bin/env python3
"""H1 Befehlswache (PreToolUse, Matcher Bash).
Prüft den ganzen Befehl, auch nach &&, ;, |, Zeilenumbruch und in $( ). Exit 2 = Aufruf gesperrt,
die Meldung auf stderr geht an Claude zurück. Exit 0 = Befehl darf laufen.
Kann der Hook die Eingabe nicht lesen, sperrt er (lieber laut als still).
Schützt vor Versehen, nicht vor Absicht: Ein Python-Skript, das selbst schreibt, erkennt er nicht.
Fälle: tests/test_befehlswache.py (N34)."""
import json, re, sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]

# Stelle, an der ein Programm beginnt, auch hinter sudo/env/caffeinate, VAR=wert, bash -c "…" und mit vollem Pfad.
START = (r"(?:^|[;&|(`\n]|\$\()\s*"
         r"(?:(?:(?:sudo|env|command|exec|nohup|time|caffeinate|xargs)(?:\s+-\S+(?:\s+[^\s-]\S*)?)*"
         r"|then|do|else|[A-Za-z_]\w*=\S*|(?:\S*/)?(?:ba|z)?sh\s+-\w*c)\s+[\"']?)*"
         r"(?:[\w.~$-]*/[\w./~$-]*/|[\w.~$-]*/)?")
GIT_OPTION = r"(?:\s+-[Cc]\s+(?:\"[^\"]*\"|'[^']*'|\S+)|\s+--?[\w-]+(?:=\S+)?)*"
PYTHON = START + r"python[\d.]*(?:\s+-\w+)*\s+"

REGELN = [
    (START + r"git" + GIT_OPTION + r"\s+(add|commit|push)\b", "git add/commit/push macht nur Julian (CLAUDE.md, Rollen)."),
    (START + r"psql\b", "psql nur über scripts/db_lesen.sh (Entscheidung B, 28.11.)."),
    (START + r"(dropdb|createdb|dropuser|createuser|pg_restore)\b", "Datenbanken anlegen, löschen oder zurückspielen startet nur Julian."),
    (r"\b(apply|review)\.py\b|ci\.agent\.(apply|review)\b", "apply.py und review.py startet nur Julian."),
    (PYTHON + r"[^;&|\n]*\s--(schreiben|ausfuehren)\b", "Läufe mit --schreiben oder --ausfuehren startet nur Julian."),
    (r"2>\s*/dev/null", "Kein 2>/dev/null: Fehler werden nicht verschluckt (Grundsatz 7)."),
    (r"\brsync\b[^;&|]*--delete", "rsync ohne --delete (Entscheidung 03.12.)."),
    (r"--single-transaction", "Migrationen öffnen BEGIN selbst, kein --single-transaction (CLAUDE.md, Migrationen)."),
    (r"\brm\s+(?:[^;&|\n]*\s)?(-[a-zA-Z]*[rR][a-zA-Z]*|--recursive)(?=\s|$|[;&|)\"'])", "Ordner löschen (rm -r) nie; Löschen nur nach Liste und Bestätigung."),
    (r"(^|[;&|(])\s*(cat|less|head|tail|grep|sed|awk)\b[^;&|]*(^|[\s/])\.env(\s|$)", ".env wird nicht gelesen."),
]

LOADER = PYTHON + r"(?:-m\s+ci\.loader\.(?P<modul>[\w.]+)|\S*src/ci/loader/(?P<pfad>[\w/]+)\.py)(?P<rest>[^;&|\n]*)"
SCHREIBT_DB = re.compile(r"INSERT\s+INTO|execute_values|\bCOPY\b|commit\(\)|to_sql", re.I)

def loader_gruende(befehl):
    """Alte Loader schreiben ohne Schalter sofort (docs/BEFEHLE.md). Ob einer dazugehört, steht in seinem Code."""
    gruende = []
    for t in re.finditer(LOADER, befehl):
        name = (t["modul"] or t["pfad"]).replace(".", "/")
        datei = REPO / "src" / "ci" / "loader" / f"{name}.py"
        if not datei.is_file():
            gruende.append(f"Loader {name} nicht gefunden, vorsorglich gesperrt.")
            continue
        code = datei.read_text(encoding="utf-8")
        trocken = "--trocken" in t["rest"].split() and '"--trocken"' in code
        if SCHREIBT_DB.search(code) and '"--schreiben"' not in code and not trocken:
            gruende.append(f"Loader {name} schreibt ohne Schalter sofort in die DB; das startet nur Julian.")
    return gruende

def pruefe(befehl):
    """Liste der Gründe, warum der Befehl gesperrt ist; leer = erlaubt."""
    befehl = befehl.replace("\\\n", " ")  # umgebrochene Befehle gehören zusammen
    # Erlaubt: der Lese-Weg selbst ruft psql intern auf, im Befehl steht nur das Skript.
    return [grund for muster, grund in REGELN if re.search(muster, befehl)] + loader_gruende(befehl)

def main():
    try:
        daten = json.load(sys.stdin)
        befehl = daten["tool_input"]["command"]
        treffer = pruefe(befehl)
    except Exception as fehler:  # laut, nicht still
        print(f"Befehlswache: Eingabe nicht lesbar ({fehler}); Aufruf vorsorglich gesperrt.", file=sys.stderr)
        return 2
    if treffer:
        print("Befehlswache hat gesperrt:\n- " + "\n- ".join(treffer) +
              "\nBefehl: " + befehl[:300] +
              "\nWenn der Schritt nötig ist: Julian den fertigen Befehl geben.", file=sys.stderr)
        return 2
    return 0

if __name__ == "__main__":
    sys.exit(main())
