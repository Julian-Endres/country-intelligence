---
name: sessionende
description: Sessionende im Projekt Country Intelligence. Aktualisiert den Backlog im Obsidian-Vault, macht den Verbrauchs-Check und schreibt die Sitzungsdatei nach kontext/sitzungen/. Nutzen bei /sessionende oder wenn Julian die Session beenden will.
---

# Sessionende

Ziel: Die nächste Session kann ohne Rückfragen anschließen. Offene Arbeit steht **nur** im Backlog, die Sitzungsdatei hält fest, was entschieden, korrigiert und gelernt wurde.

1. **Backlog aktualisieren** (Obsidian-Vault `~/Documents/Obsidian/Country Intelligence/backlog/`). Für jeden Eintrag, an dem gearbeitet wurde: Datei lesen, unter „Befund / Beleg“ einen Absatz `**Stand TT.MM.JJJJ:** …` ergänzen (was erledigt ist, nächster Schritt), im Kopf `status` und `geaendert` setzen, bei Erledigtem `erledigt_am`. Neue Funde als neue Datei in `offen/` mit der nächsten freien CI-Nummer und Herkunft (höchste Nummer in `offen/`, `archiv/` und `../ideen/` suchen); Ideen ohne nächsten Schritt nach `../ideen/`. Erledigte Dateien verschiebt Julian nach `archiv/JJJJ/`. Danach **jede geänderte Datei neu lesen** und prüfen (Kopf vollständig, Backticks um Dateinamen, Codes und Pfade, keine Dateinamen in Titeln).
2. **Repo-Stand nennen:** `git --no-pager status -sb`. Was uncommittet ist, mit dem fertigen `git add`-Befehl (Dateien einzeln, nie `git add .`) und einer Commit-Nachricht für Julian. Claude committet und pusht nicht.
3. **Verbrauchs-Check:** Modell(e) der Session, Wochenstand vorher → nachher (Julian fragen), teuerster Schritt, **eine** Empfehlung für die nächste Session.
4. **Sitzungsdatei schreiben:** `kontext/sitzungen/JJJJ-MM-TT_<thema>.md` (lokal, nicht im Repo). Gibt es für das Thema heute schon eine Datei, einen Abschnitt „Danach: …“ anhängen statt eine neue anzulegen. Aufbau:
   - Titel mit Datum und Thema, darunter **Kurzfassung** (Ergebnis, Commits, nächster Schritt mit Backlog-ID)
   - **Entscheidungen (Julian)**, je mit Datum
   - **Korrekturen** (Fehler von Claude, ehrlich und konkret)
   - **Muster** (was strukturell gelernt wurde)
   - **Geprüft / nicht geprüft** (mit Kontrollzahlen)
   - **Verbrauch**
   - **Herkunft** am Ende (welche Dateien, Logs, Abfragen)
   Keine eigene Offen-Liste: offen ist nur, was im Backlog steht.
5. **Kurze Abschlussnachricht** an Julian: was fertig ist, was er noch ausführen oder committen muss, Pfad der Sitzungsdatei.
