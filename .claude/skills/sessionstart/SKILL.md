---
name: sessionstart
description: Sessionstart im Projekt Country Intelligence. Liest die letzte Sitzungsdatei, den Backlog im Obsidian-Vault und git status und fragt nach dem Verbrauchsstand. Nutzen bei /sessionstart oder wenn Julian eine neue Arbeitssession beginnt.
---

# Sessionstart

Ziel: In wenigen Minuten wissen, wo die Arbeit steht, ohne mehr Kontext zu laden als nötig. Am Ende steht **eine** Empfehlung für den nächsten Schritt.

1. **Letzte Sitzungsdatei lesen.** `ls -t kontext/sitzungen/ | head -3`, dann die neueste lesen, bei langen Dateien zuerst die Kurzfassung und die letzten Abschnitte. Die alten Chat-Dokus aus dem `claude.ai`-Projekt liegen in `kontext/` und werden nur bei Bedarf per `grep` gesucht.
2. **Backlog lesen** (Obsidian-Vault `~/Documents/Obsidian/Country Intelligence/backlog/`, Ordner `offen/` und `neu/`; Notion ist seit 13.12. nur Archiv). Nur die Einträge mit `status: in_arbeit`, `wartet_julian` und `pruefen` suchen, nicht alle: `grep -lE "^status: (in_arbeit|wartet_julian|pruefen)" offen/*.md neu/*.md`, davon nur Titel und Priorität lesen (`grep -hE "^(id|titel|prio|status):"`). Ganze Dateien nur für die Einträge, an denen heute gearbeitet wird.
3. **Repo-Stand:** `git --no-pager status -sb` und `git --no-pager log --oneline -5`. Uncommittete Änderungen und nicht gepushte Commits ausdrücklich nennen.
4. **Verbrauch:** Modell dieser Session nennen und Julian nach dem Wochenstand fragen (`/usage` in Claude Code oder in der App unter Einstellungen → Nutzung). Richtwert aus `CLAUDE.md`: Liegt der Wochenstand über dem Anteil der verstrichenen Woche, nur Sonnet und kurze Sessions.
5. **Antwort an Julian** (kurz, Deutsch): Stand in drei bis fünf Zeilen, offene Entscheidungen von Julian, **eine** Empfehlung für den nächsten Schritt mit Umfang als Schätzung. Dann auf Julians Ansage warten („Reden ist Standard“).

Nicht tun: nichts reparieren, was beim Lesen auffällt (Funde gehören ins Backlog), keinen Backlog-Eintrag ändern, keine langen Logs oder Dumps lesen.
