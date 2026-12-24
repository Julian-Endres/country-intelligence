# Design der Analyseseiten

**Stand:** 12.12.2026 · entstanden an der Peru-Seite, dort am Desktop, bei 800 px und bei 375 px geprüft.

Vorlage ist `reports/analysen/ENTWURF_2026-12-12_peru_magazin.html` (liegt nur lokal, `reports/` ist nicht im Repo). Stil: Datenjournalismus einer Zeitung, hell, ruhig, ohne Effekte.

## Grundsätze
1. **Die Überschrift ist der Befund**, nicht das Thema („Peru: stabile Preise, wenig Ausgleich und Vertrauen“).
2. **Von oben nach unten genauer:** Urteil je Bereich, eine Grafik, Ergebnis in Worten, Einzelwerte, Vorgehen, Grenzen, Rechenweg.
3. **Eine Grafik, eine Frage.** Keine Zahl ohne Vergleich.
4. **Farbe nur mit Bedeutung.** Blau ist das untersuchte Land, Grün und Rot sind Befunde, Grau ist neutral.
5. **Befund erst ab Schwelle** (bei Peru mehr als 5 Punkte). Die Schwelle steht auf der Seite.
6. **Direkt beschriften statt Legende.** Wo ein Aufbau erklärt werden muss: ein Lesebeispiel mit echten Werten.
7. **Keine Hover-Pflicht.** Alles Wichtige ist ohne Maus lesbar (Handy, Druck).

## Farben
| Zweck | Variable | Wert |
|---|---|---|
| Seite / Karte | `--bg` / `--surface-1` | `#f7f5ef` / `#fffdf8` |
| Linien / Balkengrund | `--line` / `--track` | `#d3d0c6` / `#e6e3db` |
| Text: normal, zweitrangig, leise | `--text-primary`, `--text-secondary`, `--text-muted` | `#222725`, `#424945`, `#626762` |
| Untersuchtes Land | `--peru` (beim nächsten Land in `--fokus` umbenennen) | `#315b88` |
| Vergleich Region (gestrichelt) | `--sa` | `#777b75` |
| Vergleich Welt (durchgezogen) | `--welt` | `#252925` |
| Besser / schlechter / neutral | `--plus-t`, `--minus-t`, `--neutral` | `#24664f`, `#a04630`, `#777b75` |

Nur helles Design (`color-scheme: light`).

## Schrift und Maße
| Element | Schrift |
|---|---|
| `h1`, `h2`, Bereichsnamen | Arial Narrow, 800, `h1` 36–62 px, `h2` 25–32 px |
| Fließtext, Ergebnis, Unterzeile | Georgia, 16–20 px |
| Zahlen, Tabellen, Beschriftungen | Arial, Ziffern mit `tabular-nums` |
| Kleine Zwischentitel | 11–12 px, Großbuchstaben, gesperrt |

Seitenbreite höchstens 1220 px. Umbrüche bei **980 px** (drei Spalten werden untereinander, Kacheln zweispaltig) und **620 px** (Handy, einspaltig). Kein seitliches Scrollen.

## Texte
- **Fett** nur auf den tragenden Wörtern, höchstens ein bis zwei Stellen je Absatz.
- Stichpunkte, wo mehrere gleichartige Punkte stehen, sonst kurze Absätze.
- Fachwörter beim ersten Auftreten erklären („Median ist das mittlere Land“).
- Keine interne Vorgeschichte (verworfene Ideen, frühere Fassungen).
- Grenzen offen nennen: Rang ist keine Ursache, Wohlstand wirkt mit, Jahre und Länderzahlen nennen, Auswahl und Gewichte sind Entscheidungen.

## Bausteine
| Baustein | Klasse / Stelle | Wozu |
|---|---|---|
| Kopf mit Befund | `.hero`, `.kicker`, `h1 em`, `.frage` | Aussage und Frage |
| Urteilsblöcke | `.zahlen > .z` (`.mix`, `.neu`, `.neg`), Quadrate `.q i` (`.o`, `.n`, `.u`) | ein Wort je Bereich, ein Quadrat je Kennzahl |
| Abweichungsgrafik | `#abw`, `.abw-*` | sortiert, Werte am Balkenende, grauer Streifen für neutral |
| Ergebniskasten | `.fazit`, `ul.befund`, `.deutung` | Befund in Worten, dann Einordnung |
| Lesebeispiel | `figure.bsp` | erklärt die Kachel an einem echten Wert |
| Kacheln | `#bereiche > .bereich > .kachel` (im Skript erzeugt) | Wert, Vergleich, Rang, Abstand |
| Vorgehen | `ol.schritte` | höchstens vier Schritte |
| Grenzen | `.card ul.grenzen` | was die Zahlen nicht sagen |
| So geprüft | noch ohne Klasse, erster Fall ist Peru | kleiner Kasten: bekannte Fehler der gezeigten Kennzahlen aus `known_issues`, in einfachen Worten |
| Rechenweg | `#rechnung`, `.rb`, `.rz` (aus `Z`) | ein Beispiel, dann alle Gewichte mit Jahr und Länderzahl |

## Daten in der Seite
- `K`: je Kennzahl `[Bereich, Name, Wert, Median, Rang, Länder in der Region, Jahr, Länder weltweit]`. Grafik, Kacheln und Rechenweg lesen daraus.
- `MISST` (Satz je Kachel), `FRAGE` (Frage je Bereich), `Z` (Zutaten und Gewichte).
- Abfrage: `reports/analysen/2026-12-11_usa_china/seite_suedamerika_aktuell.sql`.

## Für ein neues Land oder Thema
**Kommt nicht automatisch mit**, weil es fest im Text oder Code steht:
1. In der Abfrage `'PER'` und `'South America'` ersetzen.
2. `K` neu füllen. Bei anderen Kennzahlen auch `MISST`, `FRAGE`, `Z`.
3. Überschrift, Urteilsblöcke (Wort, Quadrate, Zählzeile), Überschrift über der Grafik und Ergebniskasten neu schreiben.
4. **Achse der Grafik prüfen:** `lo=-36`, `hi=25` und `ticks` passen nur zu Peru. Größere Abstände ragen sonst hinaus.
5. Lesebeispiel: Zahlen und die Positionen in Prozent anpassen.
6. Rechenbeispiel, Grenzen, Quellen und Stand im Fuß anpassen.

## Abnahme
- [ ] Jede Zahl aus der Abfrage, Kontrollländer verglichen
- [ ] Desktop, 800 px und 375 px angesehen, keine Fehler in der Konsole
- [ ] Überschriften und Ergebnis passen noch zu den Zahlen
- [ ] Jahre, Länderzahl und Schwelle stehen auf der Seite
- [ ] Kasten „So geprüft“ nennt die bekannten Fehler der gezeigten Kennzahlen
- [ ] War das Stück vorher privat: Lizenzen geprüft und alle Werte neu kontrolliert
