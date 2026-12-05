"""
Kosten und Gesamtgrenze einer Sekretär-Serie, unabhängig von der Locale (CI-205, Entwurf Claude 05.12.2026).

Anlass: Die Nachtserie 30.11. meldete „0,00 USD“ bei rechnerisch 1,19 USD. macOS-awk liest unter
de_DE.UTF-8 „0.43“ als 0, die Gesamtgrenze griff deshalb nie. Danach entstanden drei Varianten
(LC_ALL=C je awk-Aufruf, export LC_ALL=C, Python im Heredoc). Diese Datei ist der eine Ort dafür;
Serien-Skripte rufen nur noch sie auf (Vorlage in src/ci/agent/README.md, Abschnitt „Serien“).

Aufruf (Shell, Repo-Wurzel, venv aktiv):
  python3 -m ci.agent.serie kosten --seit logs/.serie_<datum>.start
        Summe der rechnerischen USD aller Läufe in runs/, deren protokoll.md neuer als die Marke ist
        (verworfene eingeschlossen), immer mit Punkt: 1.19
  python3 -m ci.agent.serie frei --seit logs/.serie_<datum>.start --grenze 2.5
        Exit 0: Grenze noch nicht erreicht, nächster Lauf darf starten.
        Exit 1: Grenze erreicht. Exit 2: Fehler (Marke fehlt, Grenze unlesbar, Kosten unbekannt).
        Jeder Exit ungleich 0 heißt „nicht starten“: Ein Fehler stoppt die Serie, statt die Grenze still
        auszuhebeln (auch ein Absturz von Python endet mit 1).

Kosten je Lauf: kosten.json (total_cost_usd), sonst die Zeile „Kosten (rechnerisch): x USD“ im Protokoll
(mit Warnung). Abgebrochene Läufe ohne Kostenangabe (z. B. Nutzungslimit, die CLI liefert dann keine
Kosten) zählen 0, mit Warnung auf stderr. Ein regulär beendeter Lauf ohne jede Kostenangabe ist ein Fehler.
"""

import argparse
import json
import re
import sys
from pathlib import Path

from ci.gemeinsam import pfade

KOSTEN_ZEILE = re.compile(r"Kosten \(rechnerisch\): ([0-9]+(?:\.[0-9]+)?) USD")


class KostenUnbekannt(Exception):
    pass


def kosten_lauf(d: Path) -> tuple[float, str | None]:
    """Kosten eines Lauf-Ordners in USD und eine Warnung (oder None)."""
    k = d / "kosten.json"
    if k.exists():
        wert = json.loads(k.read_text(encoding="utf-8")).get("total_cost_usd")
        if wert is not None:
            return float(wert), None
    text = (d / "protokoll.md").read_text(encoding="utf-8")
    m = KOSTEN_ZEILE.search(text)
    if m:
        return float(m.group(1)), f"{d.name}: kosten.json fehlt oder leer, Wert aus protokoll.md"
    if "Status: abgebrochen" in text:
        return 0.0, f"{d.name}: abgebrochen ohne Kostenangabe, zählt 0"
    raise KostenUnbekannt(f"{d.name}: keine Kostenangabe (weder kosten.json noch Protokollzeile)")


def kosten_serie(runs_dir: Path, marke: Path) -> tuple[float, list[str]]:
    """Summe über alle Läufe, deren protokoll.md neuer als die Marke ist."""
    if not marke.exists():
        raise FileNotFoundError(f"Startmarke fehlt: {marke}")
    seit = marke.stat().st_mtime
    summe, warnungen = 0.0, []
    for d in sorted(p for p in runs_dir.iterdir() if p.is_dir()):
        prot = d / "protokoll.md"
        if prot.exists() and prot.stat().st_mtime > seit:
            wert, warnung = kosten_lauf(d)
            summe += wert
            if warnung:
                warnungen.append(warnung)
    return summe, warnungen


def grenze_lesen(text: str) -> float:
    """Grenze nur mit Punkt (2.5). „2,5“ ist ein Fehler, keine stille Umdeutung."""
    if not re.fullmatch(r"[0-9]+(?:\.[0-9]+)?", text.strip()):
        raise ValueError(f"Grenze '{text}' nicht lesbar, erwartet z. B. 2.5 (Punkt als Dezimalzeichen)")
    return float(text)


def main(argv=None) -> int:
    ap = argparse.ArgumentParser(prog="python3 -m ci.agent.serie", description=__doc__.split("\n\n")[0])
    ap.add_argument("befehl", choices=["kosten", "frei"])
    ap.add_argument("--seit", required=True, help="Startmarke der Serie (Datei, deren Änderungszeit zählt)")
    ap.add_argument("--grenze", help="Gesamtgrenze in USD (nur für frei), Punkt als Dezimalzeichen")
    ap.add_argument("--runs", default=None, help="Lauf-Ordner (Standard: runs/ im Repo)")
    a = ap.parse_args(argv)
    runs_dir = Path(a.runs) if a.runs else pfade.REPO_ROOT / "runs"
    try:
        if a.befehl == "frei" and a.grenze is None:
            raise ValueError("frei braucht --grenze")
        grenze = grenze_lesen(a.grenze) if a.befehl == "frei" else None
        summe, warnungen = kosten_serie(runs_dir, Path(a.seit))
    except (OSError, ValueError, KostenUnbekannt, json.JSONDecodeError) as e:
        print(f"FEHLER ci.agent.serie: {e}", file=sys.stderr)
        return 2
    for w in warnungen:
        print(f"WARNUNG: {w}", file=sys.stderr)
    if a.befehl == "kosten":
        print(f"{summe:.2f}")
        return 0
    return 0 if summe < grenze else 1


if __name__ == "__main__":
    sys.exit(main())
