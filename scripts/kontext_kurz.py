"""
Erzeugt docs/KONTEXT_KURZ.md aus docs/ENTSCHEIDUNGEN.md (Pflichtlektüre, Kurzfassung).
Die erzeugte Datei wird nie von Hand gepflegt (Regel 8: ein Ort je Wahrheit).

Aufruf (Repo-Ordner, Shell):
    python3 scripts/kontext_kurz.py             # Datei neu erzeugen
    python3 scripts/kontext_kurz.py --pruefen   # nur prüfen, ob die Kurzfassung noch zu den Quellen passt
    python3 scripts/kontext_kurz.py --liste     # Einträge zeigen, die wegfallen (ersetzt) oder nur teilweise ersetzt sind

Exit-Code 0 = in Ordnung, 1 = Fehler oder Kurzfassung veraltet.

Was je Entscheidung in die Kurzfassung kommt: Datum, Kernsatz, Backlog-Nummern.
Was wegfällt: Einträge mit der Zeile `[Archiv]` am Anfang, Einträge, deren Kursivvermerk
sie als abgelöst ausweist („Ersetzt durch …“, „Überholt durch …“, „Ersetzt am …“), die Herkunftszeile.
Teilweise abgelöste Einträge bleiben, mit Vermerk.
Abbruch statt Überspringen (Regel 7): Eintrag ohne Datum oder ohne fetten Kernsatz;
Abschnitt in ARBEITSREGELN.md, den die Zuordnungstabelle nennt, fehlt.
"""
import hashlib
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
F_ENT = os.path.join(ROOT, "docs", "ENTSCHEIDUNGEN.md")
F_REG = os.path.join(ROOT, "docs", "ARBEITSREGELN.md")
F_OUT = os.path.join(ROOT, "docs", "KONTEXT_KURZ.md")

# Aufgabe -> Abschnitte von docs/ARBEITSREGELN.md (Nummer) und weitere Dateien.
# Feste Liste im Skript: ändert sich die Gliederung, bricht der Lauf ab.
ZUORDNUNG = [
    ("Sekretär-Agent, Serien, Kästen, Leitfäden", [9, 2], "`src/ci/agent/README.md`"),
    ("Migration, Löschen, Backup", [4, 5, 8], "`docs/PIPELINE_STANDARD.md`, `docs/BEFEHLE.md`"),
    ("Loader, neue Quelle, Länderzuordnung", [8, 5, 7], "`docs/PIPELINE_STANDARD.md`, `src/ci/gemeinsam/laender/README.md`"),
    ("Datenprüfung, Analyse, Zusammenhänge", [2, 3, 8], "`docs/DATENKARTE.md`, dann eine Datei in `docs/datenkarte/`; `docs/SOURCES_AVAILABLE.md` (Stand per Abfrage prüfen)"),
    ("Suche, Begriffsebene", [3, 7], "`src/ci/suche/README.md`, `docs/SUCHE_REGELN.md`, `docs/ROLLEN_REGELN.md`"),
    ("Notion (Backlog, Datensatz-Seiten)", [10], "Notion-Regeln in `CLAUDE.md`"),
    ("Skripte, Terminal, Befehle für Julian", [11], "`docs/BEFEHLE.md`"),
    ("Verbrauch, Modellwahl, Session-Planung", [13], "`docs/VERBRAUCH.md`"),
    ("Zusammenarbeit, Schreibstil, Antworten", [1, 12], "-"),
]

DATUM = re.compile(r"^(\d\d\.(?:\d\d\.|/\d\d\.\d\d\.)?|Juli\.|Mai\.)")
ABGELOEST_GANZ = re.compile(r"^(Ersetzt|Überholt) (durch|am)|^Backup ersetzt")
ABGELOEST_IRGENDWO = re.compile(r"(?i)\b(ersetzt|überholt) (durch|am)\b")
NUMMER = re.compile(r"(?:CI-|#)(\d+)")


def lies(pfad):
    with open(pfad, encoding="utf-8", newline="") as f:
        return f.read()


def fingerabdruck(*pfade):
    h = hashlib.sha256()
    for p in pfade:
        with open(p, "rb") as f:
            h.update(f.read())
    return h.hexdigest()[:16]


def eintraege(text):
    """Liefert (Abschnitt, Zeile) je Aufzählungspunkt. Mehrzeilige Einträge gibt es in der Datei nicht,
    Unterpunkte (zwei Leerzeichen eingerückt) gehören zur Zeile davor."""
    abschnitt, ergebnis = None, []
    for zeile in text.split("\n"):
        if zeile.startswith("## "):
            abschnitt = zeile[3:].strip()
        elif zeile.startswith("---"):
            break  # Herkunftszeile am Ende
        elif zeile.startswith("- ") and abschnitt:
            ergebnis.append([abschnitt, zeile])
        elif zeile.startswith("  - ") and ergebnis:
            ergebnis[-1][1] += " " + zeile.strip()[2:]
    return ergebnis


def kernsatz(zeile):
    """Datum und fetter Kernsatz. Abbruch, wenn eines fehlt."""
    rest = zeile[2:]
    archiv = rest.startswith("[Archiv]")
    rest = rest.replace("[Archiv]", "", 1).strip()
    m = re.match(r"\*+\(?", rest)
    kern_start = rest[m.end():] if m else rest
    d = DATUM.match(kern_start)
    if not d:
        raise ValueError("kein Datum am Anfang: " + zeile[:90])
    datum = d.group(1)
    fett = re.findall(r"\*\*(.+?)\*\*", rest)
    if not fett:
        raise ValueError("kein fetter Kernsatz (Regel E2): " + zeile[:90])
    k = fett[0]
    if k.startswith(datum):
        k = k[len(datum):].strip()
    # Endet der fette Teil nicht mit Satzende, folgt der Rest des ersten Satzes (sonst bleibt nur ein Stichwort).
    if len(k) < 45 and not re.search(r"[.!?)]$", k):
        nach = rest.split(fett[0] + "**", 1)[-1]
        satz = re.split(r"(?<=[a-zäöüß\)`])\. ", nach.replace("**", ""), maxsplit=1)[0].strip()
        k = re.sub(r"\s+([,;.])", r"\1", (k + " " + satz).strip())
    k = re.sub(r"\s+([,;.])", r"\1", k)
    if len(k) > 170:
        k = k[:167].rstrip() + "..."
    return archiv, datum, k.replace("`", "").strip()


def klassifiziere(zeile):
    kursiv = re.findall(r"(?<!\*)\*([^*]+)\*(?!\*)", zeile)
    ganz, teil = None, None
    for k in kursiv:
        k = k.strip()
        if ABGELOEST_GANZ.match(k):
            ganz = k
        elif ABGELOEST_IRGENDWO.search(k) or k.startswith("Teilweise"):
            teil = k
    return ganz, teil


def erzeuge():
    ent, reg = lies(F_ENT), lies(F_REG)
    fehler, abschnitte, weg, teilweise, archiv_n = [], {}, [], [], 0
    for abschnitt, zeile in eintraege(ent):
        try:
            archiv, datum, k = kernsatz(zeile)
        except ValueError as e:
            fehler.append(str(e))
            continue
        if archiv:
            archiv_n += 1
            continue
        ganz, teil = klassifiziere(zeile)
        if ganz:
            weg.append((datum, k[:70], ganz[:80]))
            continue
        nummern = sorted({int(n) for n in NUMMER.findall(zeile)})
        nr = " (" + ", ".join("CI-%d" % n for n in nummern) + ")" if nummern else ""
        vermerk = " *[teilweise ersetzt: %s]*" % teil[:90] if teil else ""
        if teil:
            teilweise.append((datum, k[:70], teil[:80]))
        abschnitte.setdefault(abschnitt, []).append("- %s %s%s%s" % (datum, k, nr, vermerk))
    # Zuordnung prüfen: jeder genannte Abschnitt muss in ARBEITSREGELN.md stehen
    vorhanden = {int(n) for n in re.findall(r"^## (\d+)\.", reg, flags=re.M)}
    for aufgabe, nummern, _ in ZUORDNUNG:
        for n in nummern:
            if n not in vorhanden:
                fehler.append("Zuordnung '%s': Abschnitt %d fehlt in ARBEITSREGELN.md" % (aufgabe, n))
    return abschnitte, weg, teilweise, archiv_n, fehler, reg


def titel_je_nummer(reg):
    return {int(n): t.strip() for n, t in re.findall(r"^## (\d+)\.\s*(.+)$", reg, flags=re.M)}


def schreibe(abschnitte, archiv_n, reg):
    titel = titel_je_nummer(reg)
    z = [
        "# Kontext-Kurzfassung – Country Intelligence",
        "",
        "<!-- ERZEUGT von scripts/kontext_kurz.py, nicht von Hand ändern. Quelle: docs/ENTSCHEIDUNGEN.md. "
        "Quellen-Fingerabdruck: %s -->" % fingerabdruck(F_ENT, F_REG),
        "",
        "Pflichtlektüre neben `CLAUDE.md` (automatisch geladen). Hier steht je Entscheidung **Datum, Kernsatz und Backlog-Nummer**. "
        "Begründung und Zusammenhang stehen in `docs/ENTSCHEIDUNGEN.md`: bei Widerspruch oder Unklarheit dort nachschlagen "
        "(`grep -n` auf Datum oder Stichwort). Abgelöste Einträge fehlen hier. Neue Entscheidungen kommen nur in "
        "`docs/ENTSCHEIDUNGEN.md`, danach `python3 scripts/kontext_kurz.py`.",
        "",
        "## Zuordnung: Aufgabe → was zusätzlich lesen",
        "",
        "Aus `docs/ARBEITSREGELN.md` nur die genannten Abschnitte lesen (`grep -n '^## ' docs/ARBEITSREGELN.md` zeigt die Zeilen).",
        "",
        "| Aufgabe | Abschnitte in `ARBEITSREGELN.md` | Weitere Dateien |",
        "|---|---|---|",
    ]
    for aufgabe, nummern, dazu in ZUORDNUNG:
        z.append("| %s | %s | %s |" % (aufgabe, ", ".join("§%d %s" % (n, titel[n]) for n in nummern), dazu))
    z.append("")
    for abschnitt, zeilen in abschnitte.items():
        z.append("## " + abschnitt)
        z.extend(zeilen)
        z.append("")
    return "\n".join(z).rstrip() + "\n"


def main():
    modus = sys.argv[1] if len(sys.argv) > 1 else ""
    if modus not in ("", "--pruefen", "--liste"):
        print("Unbekannte Option: %s (erlaubt: --pruefen, --liste)" % modus)
        return 1
    abschnitte, weg, teilweise, archiv_n, fehler, reg = erzeuge()
    if fehler:
        print("FEHLER (%d), nichts geschrieben:" % len(fehler))
        for f in fehler:
            print("  -", f)
        return 1
    if modus == "--liste":
        print("Fallen weg (abgelöst), %d:" % len(weg))
        for d, k, v in weg:
            print("  %s %s | %s" % (d, k, v))
        print("Bleiben mit Vermerk (teilweise ersetzt), %d:" % len(teilweise))
        for d, k, v in teilweise:
            print("  %s %s | %s" % (d, k, v))
        print("Mit [Archiv] markiert: %d" % archiv_n)
        return 0
    neu = schreibe(abschnitte, archiv_n, reg)
    if modus == "--pruefen":
        if not os.path.exists(F_OUT):
            print("FEHLER: docs/KONTEXT_KURZ.md fehlt. python3 scripts/kontext_kurz.py ausführen.")
            return 1
        if lies(F_OUT) != neu:
            print("VERALTET: docs/KONTEXT_KURZ.md passt nicht zu den Quellen. python3 scripts/kontext_kurz.py ausführen.")
            return 1
        print("OK: Kurzfassung passt zu den Quellen (%s)." % fingerabdruck(F_ENT, F_REG))
        return 0
    with open(F_OUT, "w", encoding="utf-8", newline="") as f:
        f.write(neu)
    n = sum(len(v) for v in abschnitte.values())
    print("geschrieben: %s | %d Einträge, %d abgelöst weggelassen, %d archiviert, %d Zeichen"
          % (os.path.relpath(F_OUT, ROOT), n, len(weg), archiv_n, len(neu)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
