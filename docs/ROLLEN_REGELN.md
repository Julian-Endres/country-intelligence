# Rollen-Regelwerk der Begriffsebene

**Stand:** 05.12.2026 · Status: **Entwurf (D1/D2), wartet auf Julians Abnahme** · gilt für `begriffe_indikatoren.csv` und die Tabelle `search_concept_indicators` · Regeln der Suche: `docs/SUCHE_REGELN.md`

## Kurzfassung
Jede Zeile verbindet einen Code mit einem Konzept und sagt, **wie gut der Code das Konzept misst**. Es gibt fünf Rollen. Die Regeln R1–R12 prüft `src/ci/suche/pruefe_rollen.py`. Ein Verstoß gegen eine harte Regel bricht ab, eine weiche Regel erzeugt eine Warnung für die Liste an Julian.

## Die fünf Rollen
| Rolle | Bedeutung | Test-Frage | Positiv-Beispiel |
|---|---|---|---|
| `haupt` | Erste Wahl, misst das Konzept direkt und für das ganze Land | „Würde ich diesen Code nennen, wenn jemand nur einen will?“ | `K_INFLATION` → `WB:FP.CPI.TOTL.ZG` (Inflation, Verbraucherpreise) |
| `variante` | Misst dasselbe wie ein `haupt`, aber anders gerechnet (andere Quelle, Preisbasis, Methode, Einheit) | „Kann der Code den `haupt` ersetzen, mit anderem Blickwinkel?“ | `K_INFLATION` → `WB:NY.GDP.DEFL.KD.ZG` (Inflation über den BIP-Deflator) |
| `teil` | Misst einen Ausschnitt: Untergruppe (Geschlecht, Alter, Stadt/Land), Teilkomponente eines Index, einzelne Kategorie | „Braucht man mehrere davon, um das Ganze zu sehen?“ | `K_INFEKTIONEN` → `WB:SH.HIV.1524.FE.ZS` (HIV bei jungen Frauen) |
| `verwandt` | Anderes Konzept, oft gemeinsam gebraucht: Ursache, Folge, Kontext | „Hilft der Code beim Erklären, misst aber nicht das Konzept selbst?“ | `K_INFLATION` → `WB:PA.NUS.FCRF` (Wechselkurs) |
| `nicht_gleich` | Klingt ähnlich, misst etwas anderes; Warnung | „Würde jemand den Code versehentlich nehmen?“ | `K_DROGENMARKT` → `WHO:drug_deaths` (psychische **und** Substanzstörungen) |

**Abgrenzung variante / teil:** Eine Variante deckt das ganze Land und das ganze Konzept ab, ein Teil nicht. Arbeitslosigkeit der Frauen ist `teil`, Arbeitslosigkeit nach ILO-Schätzung statt nationaler Angabe ist `variante`.

**Abgrenzung teil / verwandt:** Ein Teil gehört zum Konzept (Protein ist Teil der Ernährung), ein verwandter Code gehört zu einem anderen Konzept (Übergewicht ist eine Folge der Ernährung).

## Messart (Spalte `messart`, D2)
| Messart | Bedeutung | Erkennung (Einheit, sonst Name, sonst `scale_type`) |
|---|---|---|
| `anteil` | Prozent oder Anteil an einer Gesamtheit | „percent“, „%“, „share“, „fraction“ |
| `pro_kopf` | je Person oder je 1.000/100.000 | „per capita“, „per person“, „per 1,000“, „per 100,000“, „per woman“, „per 100 people“ |
| `absolut` | Zählung oder Summe | Dollar, Personen, Tonnen, Tote, Ereignisse, Fläche |
| `veraenderung` | Wachstum oder Veränderung gegen Vorjahr/Basisjahr | „annual % change“, „percent per year“, „growth“ |
| `index` | Index, Skala, Punktwert, Kategorie | keine Einheit und `scale_type` index, ordinal oder binary |

Die Messart wird abgeleitet, nicht von Hand gesetzt. Wo die Ableitung falsch ist, liegt der Fehler meist in `unit` der DB, das ist dann ein Befund für den Backlog.

## Regeln
| Nr. | Regel | Art |
|---|---|---|
| R1 | Jede Zeile hat genau eine der fünf Rollen, kein Code steht zweimal im selben Konzept. | hart |
| R2 | Jedes Konzept hat mindestens einen `haupt`. | hart |
| R3 | Höchstens **ein** `haupt` je Messart und höchstens **drei** `haupt` je Konzept (D2). | hart |
| R4 | Eine Untergruppe (Geschlecht, Altersgruppe, Stadt/Land) ist nie `haupt` oder `variante`, sondern `teil`. | hart |
| R5 | `nicht_gleich` braucht einen Text in `nicht_verwechseln_leitfaden`. | hart |
| R6 | Jeder Code ist im Export aktiv. | hart |
| R7 | `haupt` sollte breit (≥ 100 Länder) und aktuell (letztes Jahr ≥ 2015) sein. Sonst steht das im Hinweis, oder ein besserer Code wird `haupt`. | weich (Warnung) |
| R8 | Ein Code ist in höchstens einem Konzept `haupt`. | weich (Warnung) |
| R9 | Hierarchie: Der Oberbegriff existiert, es gibt keinen Kreis und höchstens 3 Ebenen. Ein Oberbegriff braucht keinen eigenen `haupt` (R2), er zeigt die `haupt` seiner Unterkonzepte. | hart |
| R10 | Ein Suchwort muss nach dem Entfernen der Stoppwörter noch etwas treffen. Phrasen aus nur Stoppwörtern treffen nie; Phrasen ab 3 Wörtern, die auf ein Wort schrumpfen, werden zur Durchsicht gelistet. Geprüft mit derselben `tokens()`-Funktion wie die Suche. | weich (Warnung) |
| R11 | Ein Suchwort steht in höchstens einem Konzept, im speziellsten. Doppelte zwischen Ober- und Unterbegriff sind Reste von Umzügen. Bewusst doppelt, weil mehrdeutig: „Luft verpesten“ (CO2 und Luftverschmutzung; 28er-Test erwartet CO2). Bereinigung 05.12.: 18 Wörter (`woerter_loeschliste_2026-12-05.csv`) und 2 Phrasen ohne Inhaltswort (`woerter_loeschliste_2026-12-05_R10.csv`). | weich (Warnung) |
| R12 | Jedes Konzept in `themen.csv` (Spalte `konzepte_in_reihenfolge`) existiert, jede `thema_id` ist eindeutig. | hart |

**Verschiedene Größen derselben Messart (R3-Teilung, 05.12.):** Bündelt ein Konzept verschiedene Größen derselben Messart (Schulden, Steuern, Ausgaben, alle in % des BIP), wird es in Unterkonzepte geteilt, nicht über Ausnahmen gelöst. Umgesetzt für Staatsfinanzen, Außenhandel, Arbeitszeit und Löhne sowie Beschäftigte je Sektor (`2026-12-05_r3teilung.py`, Liste `rollen_aenderungen_R3teilung.csv`). Prüffrage: „Würde jemand nach dieser Größe allein fragen?“ Wenn ja, eigenes Unterkonzept.

**Wahl bei zu vielen `haupt` (R3):** Es bleibt der Code mit den meisten Ländern, bei Gleichstand der mit dem jüngsten Jahr. Die anderen werden `variante`, außer es gibt eine dokumentierte Ausnahme in `ROLLEN_AUSNAHMEN.csv`. Julian prüft jede Herabstufung in der Änderungsliste.

## Herkunft
Rollen aus dem Pilot vom 03.12. (CI-26), Abgrenzungen neu am 05.12. nach dem Prüflauf über Charge 3. Vorbild: SKOS (W3C) für die Trennung von Begriff, Synonymen und Beziehungen; „wenige Schlüsselindikatoren je Thema“ nach Our World in Data (aus Kenntnis, nicht neu nachgelesen).
