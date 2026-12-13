#!/usr/bin/env python3
"""H1 Befehlswache (PreToolUse, Matcher Bash).
Prüft den ganzen Befehl, auch nach &&, ;, | und in $( ). Exit 2 = Aufruf gesperrt,
die Meldung auf stderr geht an Claude zurück. Exit 0 = Befehl darf laufen.
Kann der Hook die Eingabe nicht lesen, sperrt er (lieber laut als still)."""
import json, re, sys

REGELN = [
    (r"(^|[;&|(]|\$\()\s*git\s+(-C\s+\S+\s+)?(add|commit|push)\b", "git add/commit/push macht nur Julian (CLAUDE.md, Rollen)."),
    (r"(^|[;&|(]|\$\()\s*(sudo\s+)?psql\b", "psql nur über scripts/db_lesen.sh (Entscheidung B, 28.11.)."),
    (r"\b(apply|review)\.py\b|ci\.agent\.(apply|review)\b", "apply.py und review.py startet nur Julian."),
    (r"2>\s*/dev/null", "Kein 2>/dev/null: Fehler werden nicht verschluckt (Grundsatz 7)."),
    (r"\brsync\b[^;&|]*--delete", "rsync ohne --delete (Entscheidung 03.12.)."),
    (r"--single-transaction", "Migrationen öffnen BEGIN selbst, kein --single-transaction (CLAUDE.md, Migrationen)."),
    (r"\brm\s+(-[a-zA-Z]*r[a-zA-Z]*f|-[a-zA-Z]*f[a-zA-Z]*r)\b", "rm -rf nie; Löschen nur nach Liste und Bestätigung."),
    (r"(^|[;&|(])\s*(cat|less|head|tail|grep|sed|awk)\b[^;&|]*(^|[\s/])\.env(\s|$)", ".env wird nicht gelesen."),
]

def main():
    try:
        daten = json.load(sys.stdin)
        befehl = daten["tool_input"]["command"]
    except Exception as fehler:  # laut, nicht still
        print(f"Befehlswache: Eingabe nicht lesbar ({fehler}); Aufruf vorsorglich gesperrt.", file=sys.stderr)
        return 2
    # Erlaubt: der Lese-Weg selbst ruft psql intern auf, im Befehl steht nur das Skript.
    treffer = [grund for muster, grund in REGELN if re.search(muster, befehl)]
    if treffer:
        print("Befehlswache hat gesperrt:\n- " + "\n- ".join(treffer) +
              "\nBefehl: " + befehl[:300] +
              "\nWenn der Schritt nötig ist: Julian den fertigen Befehl geben.", file=sys.stderr)
        return 2
    return 0

if __name__ == "__main__":
    sys.exit(main())
