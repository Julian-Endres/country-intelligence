---
name: sessionende
description: Sessionende im Projekt Country Intelligence. Aktualisiert den Notion-Backlog, macht den Verbrauchs-Check und schreibt die Sitzungsdatei nach kontext/sitzungen/. Nutzen bei /sessionende oder wenn Julian die Session beenden will.
---

# Sessionende

Ziel: Die nächste Session kann ohne Rückfragen anschließen. Offene Arbeit steht **nur** im Backlog, die Sitzungsdatei hält fest, was entschieden, korrigiert und gelernt wurde.

1. **Backlog aktualisieren.** Für jeden Eintrag, an dem gearbeitet wurde: Seite lesen, Notiz gezielt ergänzen (Stand mit Datum, was erledigt ist, nächster Schritt), Status setzen. Neue Funde als neue Einträge mit Herkunft. Danach **jede geänderte Seite neu abrufen** und prüfen (Backticks um Dateinamen, Codes, Pfade und Domainnamen, keine falschen Links, keine Dateinamen in Titeln).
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
