# `.claude/` – was hier liegt und wer es ändert

Diese Ordner steuert Claude Code im Projekt. **Julian prüft jede Änderung als Diff und committet selbst.**

| Datei / Ordner | Was | Im Repo? | Wer ändert |
|---|---|---|---|
| `settings.json` | Berechtigungen (gesperrt: `git add/commit/push`, `apply.py`, `review.py`, `.env`), Standardmodell Sonnet, Hook H1, Auto Memory aus | ja | Claude schlägt vor, Julian committet |
| `settings.local.json` | Hooks S und E (nur auf dem Mac) | **nein**, in `.gitignore` | Julian |
| `hooks/befehlswache.py` | H1: sperrt verbotene Befehle im ganzen Befehl (PreToolUse, Bash) | ja | Julian |
| `hooks/start_kontext.py` | S: Git-Stand, letzter Abschluss, Zeitkonto, Leseplan beim Sessionstart | ja | Julian |
| `hooks/ende_pruefen.py` | E: Zeitkonto-Zeile und `letzter_check.txt` am Sessionende (`reports/zeitkonto/`) | ja | Julian |
| `skills/` | `/sessionstart`, `/sessionende` | ja | Claude schlägt vor, Julian committet |

**Kontrolle:** In Claude Code `/hooks` zeigt jeden aktiven Hook. Beschluss und Hintergrund: `docs/ENTSCHEIDUNGEN.md`, Einträge vom 13.12. (Hooks). Hooks wirken nur in Claude Code auf dem Mac, nicht in Projekt-Threads der Claude-App.
