"""Pilot der Suche: Themen-Ebene, Begriffsebene und Regionen, nur lesend (keine DB).

Aufruf (Shell, Repo-Ordner, venv aktiv):
    python3 -m ci.suche.suche_pilot "Wie ist Uruguay so reich geworden"
    python3 -m ci.suche.suche_pilot --test
Optional: --export reports/suche/pilot/db_stand/metadaten_export.json  (Namen, Länder, Zeitraum, Volltext-Rückfall)

Regeln des Piloten (Stand 03.12.2026):
- Wörter gelten als gleich bei gleichen ersten 5 Buchstaben und höchstens 4 Buchstaben Längenunterschied (Beugung ja, Zusammensetzung nein).
- Ein Thema gewinnt über den höchsten Anteil getroffener Wörter einer Alltagsfrage, bei Gleichstand die längere Frage.
- Länder und Regionen nur über die Liste regionen_alias.csv (exakt, kein Fuzzy); sie ersetzt später das Länder-Modul.
- Kein Treffer in Thema oder Konzept ist ein Befund: Der Volltext-Rückfall wird als unsicher markiert.
"""
import csv
import json
import os
import re
import sys
from collections import defaultdict

from ci.suche.ordner import TESTFRAGEN, WORK

STOP = set("wie wer was wo die der das den dem des ein eine einer in im ist sind gibt es viele wieviele menschen leute von mit zu am auf für und oder ob man hat haben ihr land länder ländern lebt leben aus an bei nach über pro mehr sich so meisten viel wenig welche welcher welches eigentlich gerade noch zum zur vom".split())
# „zum“, „zur“, „vom“ ergänzt (C, 05.12.): „zu wenig zum Leben“ schrumpfte auf „zum“ und zog „Zugang zum Meer“ zur Armut.
# Kurzwörter, die trotz 2 Buchstaben zählen (Fund 05.12.: „UN“ und „Öl“ fielen sonst weg)
KURZ = {"un", "eu", "öl", "tb", "ki"}
MAX_KONZEPTE = 4
# S9 (C, 05.12.): Weiche Stoppwörter tragen in Alltagsfragen manchmal den ganzen Sinn
# („Wie viele Menschen leben in Peru“ bestand sonst nur aus „peru“). Sie zählen nur im Rückfall,
# wenn mit den normalen Wörtern kein Konzept trifft, und dann für Frage und Phrasen gleich.
WEICH = {"menschen", "leute", "leben", "lebt", "land"}
RANG = {"haupt": 0, "variante": 1, "teil": 2, "verwandt": 3, "nicht_gleich": 4}


# Seit 11.12. liegt die Wahrheit in den DB-Tabellen search_*: Die Suche liest db_stand/ (erzeugt mit db_stand.py).
# CI_SUCHE_CSV=1 liest stattdessen die Arbeitskopie in reports/suche/pilot/, nur zum Simulieren von Änderungen (G8).
DB_DATEIEN = {"begriffe_konzepte.csv", "begriffe_woerter.csv", "begriffe_indikatoren.csv", "begriffe_zusammenhaenge.csv",
              "themen.csv", "themen_indikatoren.csv", "themen_tabellen.csv", "regionen_alias.csv"}


def lies(name):
    pfad = WORK / name if name in DB_DATEIEN else TESTFRAGEN / name
    if name in DB_DATEIEN and os.environ.get("CI_SUCHE_CSV") != "1":
        pfad = WORK / "db_stand" / name
        if not pfad.exists():
            sys.exit(f"ABBRUCH: {pfad} fehlt. Erst den DB-Stand holen: python3 -m ci.suche.db_stand (oder CI_SUCHE_CSV=1 für die Arbeitskopie)")
    with open(pfad, encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def tokens(s, weich=False):
    stop = STOP - WEICH if weich else STOP
    return [t for t in re.findall(r"[a-zäöüß0-9]+", s.lower()) if t not in stop and (len(t) > 2 or t in KURZ)]


# S1 (Revision 05.12.): Bei kurzen Wörtern (bis 4 Buchstaben) muss der Rest eine Endung sein.
# Fund: „arm“ traf „Armee“. Eine strenge Endungsregel für alle Wörter wurde getestet und verworfen
# (500er-Test: Fakt-Code oben 144 -> 130), weil Ableitungen wie globalisiert/Globalisierung wegfielen.
ENDUNGEN = {"", "e", "en", "er", "es", "s", "n", "em", "ern", "ens", "nen", "in", "innen", "ed", "ing", "ies", "y"}


def gleich(a, b):
    """Zwei Wörter gelten als gleich, wenn sie bis auf höchstens 2 Buchstaben (bei kurzen Wörtern: ganz)
    denselben Anfang haben und höchstens 4 Buchstaben in der Länge auseinanderliegen.
    Beugung ja (Zentralasien/Zentralasiens), Zusammensetzung und Fast-Treffer nein
    (Staat ≠ Staatsverschuldung, verbrennt ≠ Verbrechen). Kurzwörter (KURZ) nur exakt.
    Wörter bis 4 Buchstaben nur mit Endung (arm = armen, arm ≠ Armee)."""
    if a == b:
        return True
    m = min(len(a), len(b))
    if m < 3:
        return False
    gemeinsam = 0
    for x, y in zip(a, b):
        if x != y:
            break
        gemeinsam += 1
    brauche = m if m <= 5 else m - 2
    if gemeinsam < max(brauche, 3) or abs(len(a) - len(b)) > 4:
        return False
    if m <= 4:
        return a[gemeinsam:] in ENDUNGEN and b[gemeinsam:] in ENDUNGEN
    return True


# S6 (Länder, 06.12.): Ländernamen und Gruppen mit mehreren Wörtern („Saudi-Arabien“, „Vereinigte Staaten“).
# Teile wie „Republik“ oder „Staaten“ zählen nicht als Länderwörter, sonst gingen Inhaltswörter verloren.
_AKZENT = str.maketrans("éèêëáàâãåíìîïóòôõúùûçñ", "eeeeaaaaaiiiioooouuucn")
LAENDER_FUELL = {"republik", "vereinigte", "staaten", "neu", "insel", "inseln", "von", "und", "der", "die", "das", "de", "of", "the", "st", "sankt", "saint"}


def ortswoerter(s):
    return re.findall(r"[a-zäöüß0-9]+", s.lower().translate(_AKZENT))


# S10: Wörter, die eine Frage als Abstimmungs-/Näheverhältnis zu einem Land oder einer Gruppe kennzeichnen
ORT_HINWEIS = {"stimmt", "stimmen", "abstimmung", "abstimmen", "seite", "beeinflusst", "vereinten", "nationen", "freundlich", "nähe", "naehe", "verbündet", "bündnis"}
# S12: Häufige Nomen nach „in/im/aus/nach“, die kein Ort sind („im Schnitt“, „in Zukunft“). Nur ergänzen mit Anlass.
ORT_KEIN = {"schnitt", "durchschnitt", "vergleich", "zukunft", "zeit", "jahr", "jahren", "jahrzehnt", "welt", "ausland", "inland",
            "praxis", "summe", "prozent", "zahlen", "relation", "bezug", "folge", "richtung", "wirklichkeit", "realitaet", "realität",
            "sachen", "beruf"}  # 11.12.: „in Sachen“, „im Beruf“ (Fund im 514er-/300er-Satz)
BEUGUNG = ("", "s", "n", "en", "e", "er", "es", "em")  # „Perus“, „den Niederlanden“, „Vereinigten Staaten“ (Review 06.12.)
WARUM = {"warum", "wieso", "weshalb", "weswegen", "ursache", "ursachen", "grund", "gründe", "gruende"}
ORTSWOERTER = set()  # wird von Pilot.__init__ gefüllt (Länder-, Gruppen- und Regionswörter)


def anteil(q_woerter, phrase, weich=False):
    ps = tokens(phrase, weich)
    if not ps:
        return 0.0
    # S10 (06.12.): Eine Phrase mit Ortswort („wie Russland“, „zur EU“) trifft nur, wenn ihre Wörter in der Frage
    # direkt nebeneinander stehen. Sonst zieht jede Frage „Wie viele … in Russland“ das Konzept „Nähe zu Russland“.
    if len(ps) <= 3 and any(p in ORTSWOERTER for p in ps):
        n = len(ps)
        if not any(all(gleich(q_woerter[i + j], ps[j]) for j in range(n)) for i in range(len(q_woerter) - n + 1)):
            return 0.0
    return sum(any(gleich(q, p) for q in q_woerter) for p in ps) / len(ps)


def einmal(zeilen):
    """Je indicator_code nur die erste Zeile (Reihenfolge bleibt)."""
    gesehen, out = set(), []
    for r, k in zeilen:
        if r["indicator_code"] not in gesehen:
            gesehen.add(r["indicator_code"])
            out.append((r, k))
    return out


class Pilot:
    def __init__(self, export=None):
        self.themen = {r["thema_id"]: r for r in lies("themen.csv")}
        self.thema_ind = defaultdict(list)
        for r in lies("themen_indikatoren.csv"):
            self.thema_ind[r["thema_id"]].append((r["indicator_code"], r["rolle"]))
        self.thema_tab = defaultdict(list)
        for r in lies("themen_tabellen.csv"):
            self.thema_tab[r["thema_id"]].append(r)
        self.konzepte = {r["konzept_id"]: r for r in lies("begriffe_konzepte.csv")}
        self.woerter = defaultdict(list)
        for r in lies("begriffe_woerter.csv"):
            self.woerter[r["konzept_id"]].append(r["wort"])
        self.konz_ind = defaultdict(list)
        for r in lies("begriffe_indikatoren.csv"):
            self.konz_ind[r["konzept_id"]].append(r)
        # Hierarchie (D3): Oberbegriff -> Unterkonzepte
        self.kinder = defaultdict(list)
        for k in self.konzepte.values():
            if k.get("oberbegriff"):
                self.kinder[k["oberbegriff"]].append(k["konzept_id"])
        self.regionen = {r["alias"].lower(): r for r in lies("regionen_alias.csv")}
        self.alias_woerter = {a: tuple(ortswoerter(a)) for a in self.regionen}
        # S12: Kürzel (nur Großbuchstaben und Ziffern, z. B. EU, G7, USA) mit Originalschreibung
        self.kuerzel = {a: r["alias"] for a, r in self.regionen.items() if re.fullmatch(r"[A-Z][A-Z0-9]{1,4}", r["alias"])}
        self.region_woerter = {w for ws in self.alias_woerter.values() for w in ws if w not in LAENDER_FUELL}
        self.hang = defaultdict(list)
        for r in lies("begriffe_zusammenhaenge.csv"):
            # Julian 11.12.: nur geprüfte Paare erscheinen (Steuerung über geprueft = ja)
            if r["geprueft"] == "ja":
                self.hang[r["konzept_id"]].append(r)
        ORTSWOERTER.clear(); ORTSWOERTER.update(self.region_woerter)
        self.vokabular = set()
        for ws in self.woerter.values():
            for w in ws:
                self.vokabular.update(ortswoerter(w))
        for k in self.konzepte.values():
            self.vokabular.update(ortswoerter(k["label_de"]) + ortswoerter(k["label_en"]))
        self.ind = {}
        if export:
            for i in json.load(open(export, encoding="utf-8"))["indicators"]:
                if i["status"] == "active":
                    self.ind[i["indicator_code"]] = i

    # ---- Bausteine
    def region_roh(self, frage):
        """Länder, Gruppen und mehrdeutige Namen aus der Frage. Der längste Name gewinnt, ein Wort gehört nur zu einem Treffer
        („Guinea-Bissau“ ist nicht auch „Guinea“). Beugung nur mit „s“ am letzten Wort („Perus“), nie „Niger“ -> „Nigeria“.
        S12 (11.12.): Kürzel in Großbuchstaben (EU, AU, USA, DACH) treffen nur genau so geschrieben und ungebeugt.
        Fund: „aus“ traf die Afrikanische Union (au + s), „Dach“ hätte DACH getroffen."""
        low = frage.lower().translate(_AKZENT)
        spans = [m.span() for m in re.finditer(r"[a-zäöüß0-9]+", low)]
        tw = [low[a:b] for a, b in spans]
        orig = [frage[a:b] if len(frage) == len(low) else None for a, b in spans]
        frei = [True] * len(tw)
        treffer = []
        for alias, aw in sorted(self.alias_woerter.items(), key=lambda x: -len(x[1])):
            n = len(aw)
            kuerzel = self.kuerzel.get(alias)
            for i in range(len(tw) - n + 1):
                if not all(frei[i:i + n]):
                    continue
                if kuerzel:
                    passt = n == 1 and orig[i] == kuerzel
                else:
                    passt = all(t in (a + e for e in BEUGUNG) for t, a in zip(tw[i:i + n], aw))
                if passt:
                    treffer.append(self.regionen[alias])
                    frei[i:i + n] = [False] * n
                    break
        return treffer

    def region(self, frage):
        return [r for r in self.region_roh(frage) if r["typ"] != "mehrdeutig"]

    def im_vokabular(self, wort):
        """Suchwort oder Konzeptname, auch gebeugt (Regel S1 über gleich(): „Diktaturen“ ~ „Diktatur“)."""
        w = (ortswoerter(wort) or [""])[0]
        return w in self.vokabular or any(gleich(w, v) for v in self.vokabular if len(v) > 3 and v[:3] == w[:3])  # nicht „wie“ ~ „Wien“

    def ortsmeldungen(self, frage, treffer=None):
        """S12 (11.12.): Ortswörter, die die Suche nicht sicher zuordnen kann, werden gemeldet statt geraten.
        mehrdeutig:<wort>  Name passt zu mehreren Ländern („Korea“, „Kongo“), es wird kein Land gewählt.
        unbekannt:<wort>   Großgeschriebenes Wort nach „in/im/aus/nach“ (oder am Fragenende nach „ist/hat“), das weder
                           Land, Gruppe noch Suchwort ist („Bayern“, „Texas“, „Kosovo“). Die Suche kennt nur Staaten und Gruppen."""
        meld = [f"mehrdeutig:{ortswoerter(r['alias'])[0]}" for r in self.region_roh(frage) if r["typ"] == "mehrdeutig"]
        if treffer is None:
            treffer = self.region(frage)
        belegt = {w for r in self.region_roh(frage) for w in ortswoerter(r["alias"])}
        woerter = re.findall(r"[A-Za-zÄÖÜäöüßÀ-ÿ0-9-]+", frage)
        kandidaten = []
        for i, w in enumerate(woerter[1:], 1):
            vor = woerter[i - 1].lower()
            ende = i == len(woerter) - 1 and vor in ("ist", "hat") and not treffer
            if (vor in ("in", "im", "aus", "nach") or ende) and w[:1].isupper():
                # Mehrwort-Orte („Buenos Aires“): folgende großgeschriebene Wörter gehören dazu
                j = i + 1
                while j < len(woerter) and woerter[j][:1].isupper() and not self.im_vokabular(woerter[j]):
                    j += 1
                kandidaten.append(" ".join(woerter[i:j]))
        for w in kandidaten:
            ws = ortswoerter(w)
            if not ws or any(x in belegt or any(x.startswith(b) for b in belegt if len(b) > 3) for x in ws):
                continue
            if self.im_vokabular(ws[0]) or ws[0] in ORT_KEIN:
                continue
            meld.append(f"unbekannt:{'-'.join(ws)}")
        return meld

    def thema(self, frage):
        """Beste Alltagsfrage über alle Themen. Ein Treffer braucht mindestens die Hälfte der Wörter der
        Alltagsfrage und entweder alle Wörter oder mindestens ein Wort, das kein Länder- oder Regionsname ist
        (sonst löst „China“ allein das Thema China–Afrika aus)."""
        qs = tokens(frage)
        regionsworte = self.region_woerter
        best = []
        for tid, th in self.themen.items():
            for ph in th["alltagsfragen"].split(" | "):
                ps = tokens(ph)
                if not ps:
                    continue
                treffer = [p for p in ps if any(gleich(q, p) for q in qs)]
                a = len(treffer) / len(ps)
                if a >= 0.5 and (a == 1.0 or any(p not in regionsworte for p in treffer)):
                    inhalt = len([p for p in treffer if p not in regionsworte])
                    best.append((a, len(ps), inhalt, tid))
        best.sort(reverse=True)
        if not best:
            return None, 0
        # Stärke: 2 = mindestens zwei Inhaltswörter oder die ganze Alltagsfrage getroffen, 1 = nur ein Wort einer längeren Frage
        stark = any(b[3] == best[0][3] and (b[2] >= 2 or b[0] == 1.0) for b in best)
        return best[0][3], 2 if stark else 1

    def tiefe(self, k):
        t = 0
        while self.konzepte[k].get("oberbegriff"):
            k = self.konzepte[k]["oberbegriff"]
            t += 1
        return t

    def zeilen(self, k, rollen):
        """Eigene Zeilen des Konzepts in Rangfolge. Ein Oberbegriff ohne eigene Zeilen dieser Rollen zeigt die haupt seiner Unterkonzepte."""
        eigene = [(r, k) for r in sorted(self.konz_ind[k], key=lambda r: RANG[r["rolle"]]) if r["rolle"] in rollen]
        if eigene:
            return eigene
        return [(r, kind) for kind in self.kinder.get(k, []) for r in self.konz_ind[kind] if r["rolle"] == "haupt"]

    def code_treffer(self, qs, code):
        """S4: Welche Fragewörter trifft der Code selbst (Keywords und Name aus dem Export)?
        Ergebnis: (Menge der getroffenen Fragewörter, Zahl der Treffer im Namen)."""
        i = self.ind.get(code)
        if not i:
            return set(), 0
        kw = set(tokens(" ".join(i.get("keywords") or [])))
        name = set(tokens(i["name"]))
        hit = {q for q in qs if any(gleich(q, w) for w in kw | name)}
        return hit, sum(any(gleich(q, w) for w in name) for q in qs)

    def ordne(self, k, frage):
        """S4 (B, 05.12.): Das Konzept findet das Feld, die Keywords je Code finden den Code.
        1. haupt bleibt vor variante (die Rolle ist Julians Entscheidung); innerhalb derselben Rolle
           gewinnt der Code mit mehr getroffenen Fragewörtern.
        2. Ein teil rückt nach vorn, wenn er ein Fragewort trifft, das kein haupt/variante des Konzepts
           trifft (unterscheidendes Wort, z. B. „Mafia“, „Ärzte“, „Slums“). verwandt rückt nie vor:
           Er misst ein anderes Konzept (Fund 05.12.: „Öl“ zog sonst CO2 aus Öl vor die Ölförderung).
        3. (B2, 05.12.) Eine variante rückt vor die haupt, wenn sie ein Fragewort trifft, das weder ein haupt
           noch die Suchwörter des Konzepts treffen. Die Konzeptwörter gehören dem haupt: „demokratisch“
           fand das Konzept Demokratie und ist kein Grund, eine variante vorzuziehen.
        Länder- und Regionsnamen zählen nicht."""
        qs = [q for q in tokens(frage) if q not in self.region_woerter]
        standard = self.zeilen(k, ("haupt", "variante"))
        if not qs or not self.ind:
            return standard
        kand = [(r, kk) for kk in [k] + self.kinder.get(k, []) for r in self.konz_ind[kk] if r["rolle"] == "teil"]
        tr = {r["indicator_code"]: self.code_treffer(qs, r["indicator_code"]) for r, _ in standard + kand}
        abgedeckt = set().union(*(tr[r["indicator_code"]][0] for r, _ in standard)) if standard else set()
        haupt_woerter = set().union(*(tr[r["indicator_code"]][0] for r, _ in standard if r["rolle"] == "haupt"))
        haupt_woerter |= {q for q in qs if any(gleich(q, t) for w in self.woerter[k] for t in tokens(w))}
        def wert(x):
            hit, name = tr[x[0]["indicator_code"]]
            return (len(hit), name)
        vorn = [x for x in standard if x[0]["rolle"] == "variante" and tr[x[0]["indicator_code"]][0] - haupt_woerter]
        vorn += [x for x in kand if tr[x[0]["indicator_code"]][0] - abgedeckt]
        vorn.sort(key=lambda x: (tuple(-v for v in wert(x)), RANG[x[0]["rolle"]], -(self.ind.get(x[0]["indicator_code"], {}).get("n_countries") or 0)))
        standard = sorted(standard, key=lambda x: (RANG[x[0]["rolle"]], tuple(-v for v in wert(x))))
        # Jeder Code nur einmal: derselbe teil kann im Konzept und in einem Unterkonzept stehen (Fix 11.12.)
        return einmal(vorn + standard)

    def konzept(self, frage, weich=False):
        qs = tokens(frage, weich)
        res = []
        roh = " " + " ".join(ortswoerter(frage)) + " "
        hinweis = bool(set(ortswoerter(frage)) & ORT_HINWEIS)
        # „wie China“ gilt nur mit Hinweiswort: „Wächst Indien so schnell wie China“ ist keine Abstimmungsfrage
        for kid, ws in self.woerter.items():
            # S10: Phrasen, die nur aus Ortswörtern bestehen („zu Russland“), gelten nur, wenn sie im Wortlaut der Frage stehen
            ws = [w for w in ws if not (tokens(w) and all(t in ORTSWOERTER for t in tokens(w)))
                  or hinweis or (ortswoerter(w)[:1] != ["wie"] and ((" " + " ".join(ortswoerter(w)) + " ") in roh or (" " + " ".join(ortswoerter(w)) + "s ") in roh))]
            if weich:  # S9: im Rückfall zählen nur Phrasen mit mindestens 2 Wörtern („zu wenig zum Leben“ wäre sonst nur „leben“)
                ws = [w for w in ws if len(tokens(w, True)) >= 2]
            # Kurze Phrasen (1-2 Wörter) müssen ganz treffen, sonst zieht ein Allerweltswort
            # („meisten“, „Staat“, „Kinder“) das Konzept (Fund 05.12., Charge 3).
            a = max((anteil(qs, w, weich) if len(tokens(w, weich)) >= 3 else float(anteil(qs, w, weich) == 1.0) for w in ws), default=0)
            if a >= 0.5:
                res.append((a, kid))
        # bei gleichem Treffer gewinnt das speziellere Unterkonzept
        res = sorted(((a, self.laenge(qs, k, weich), self.tiefe(k), k) for a, k in res), reverse=True)
        # S8 (A, 05.12.): Mehrere Konzepte nur, wenn jedes ein eigenes Fragewort beiträgt
        # (Zusammenhangs- und Hintergrundfragen), höchstens MAX_KONZEPTE. Ein Konzept, das nur
        # dieselben Wörter trifft wie ein schon gewähltes, ist eine Alternative und zählt als zweites höchstens einmal.
        gewaehlt, gedeckt = [], set()
        for *_, k in res:
            eigene = self.getroffen(qs, k, weich)
            if not gewaehlt or (eigene - gedeckt):
                gewaehlt.append(k)
                gedeckt |= eigene
            if len(gewaehlt) >= MAX_KONZEPTE:
                break
        if len(gewaehlt) == 1 and len(res) > 1:
            gewaehlt.append(res[1][3])  # wie bisher: die beste Alternative als zweites Konzept
        if not gewaehlt and not weich:
            return self.konzept(frage, weich=True)  # S9
        return gewaehlt

    def getroffen(self, qs, k, weich=False):
        """Fragewörter, die eine voll getroffene Phrase des Konzepts trifft (bei langen Phrasen: die getroffenen Wörter)."""
        out = set()
        for w in self.woerter[k]:
            ps = tokens(w, weich)
            a = anteil(qs, w, weich)
            if (len(ps) >= 3 and a >= 0.5) or a == 1.0:
                out |= {q for q in qs if any(gleich(q, p) for p in ps)}
        return out

    def laenge(self, qs, k, weich=False):
        """Wortzahl der längsten voll getroffenen Phrase: „Babys die sterben“ schlägt „Babys“."""
        return max((len(tokens(w, weich)) for w in self.woerter[k] if anteil(qs, w, weich) == 1.0), default=0)

    def volltext(self, frage, n=5):
        qs = tokens(frage)
        sc = []  # n = gewünschte Anzahl; die Trefferzahl hieß bis 11.12. auch n, deshalb blieb die Liste immer leer
        for c, i in self.ind.items():
            text = " ".join([i["name"], i.get("description") or "", " ".join(i.get("keywords") or [])])
            d = tokens(text)
            treffer = sum(any(gleich(q, w) for w in d) for q in qs)
            if treffer:
                sc.append((treffer, c))
        sc.sort(key=lambda x: -x[0])
        return [c for _, c in sc[:n]]

    def beschreibe(self, code, rolle):
        i = self.ind.get(code)
        if not i:
            return {"code": code, "rolle": rolle}
        return {"code": code, "rolle": rolle, "name": i["name"], "laender": i.get("n_countries"),
                "von": i.get("first_year"), "bis": i.get("last_year"), "dabei_DEU": bool(i.get("n_deu")),
                "known_issues": i.get("n_known_issues") or 0}

    # ---- Hauptfunktion
    def ohne_gruppenwort(self, frage):
        """S10: „BRICS-Staaten“, „G7-Staaten“: das Wort „Staaten“ gehört zum Gruppennamen und ist kein Suchwort."""
        return re.sub(r"(\w+)[- ](Staaten|Länder|Ländern)\b",
                      lambda m: m.group(1) if (ortswoerter(m.group(1)) or [""])[0] in self.region_woerter else m.group(0), frage, flags=re.I)

    def suche(self, frage):
        """S11: Bei Warum-Fragen kommen zu den gefundenen Konzepten bis zu 3 mögliche Hintergründe aus
        begriffe_zusammenhaenge.csv dazu (Hypothesen, ausdrücklich so beschriftet, mit 2 Codes je Konzept)."""
        out = self.suche_basis(frage)
        out["hintergruende"] = []
        if not (set(ortswoerter(frage)) & WARUM):
            return out
        basis = self.konzept(frage)
        schon = set(basis)
        for k in basis[:2]:
            for h in self.hang.get(k, []):
                if h["hang_konzept_id"] in schon or len(out["hintergruende"]) >= 3:
                    continue
                schon.add(h["hang_konzept_id"])
                hk = h["hang_konzept_id"]
                lab = self.konzepte[hk]["label_de"]
                out["hintergruende"].append((hk, lab, h["art"], h["begruendung"]))
                da = {i["code"] for i in out["indikatoren"]}
                out["indikatoren"] += [self.beschreibe(r["indicator_code"], f"Hintergrund ({h['art']}): {lab}: {r['rolle']}")
                                       for r, _ in self.ordne(hk, frage) if r["indicator_code"] not in da][:2]
        return out

    def suche_basis(self, frage):
        reg = self.region(frage)
        frage_roh, frage = frage, self.ohne_gruppenwort(frage)
        tid, staerke = self.thema(frage)
        out = {"frage": frage_roh, "region": [(r["alias"], r["bedeutung"] + ("" if r.get("geprueft", "ja") == "ja" else " – Mitgliederliste ungeprüft"),
                                                r["anzahl_laender"]) for r in reg],
               "orte_meldung": self.ortsmeldungen(frage_roh, reg)}
        # S3 (A, 05.12.): Ein Thema gewinnt nur, wenn es mindestens zwei Inhaltswörter oder eine Alltagsfrage ganz trifft.
        # Trifft es nur ein Wort einer längeren Alltagsfrage, kommt es erst nach den Konzepten (vor dem Volltext).
        # Fund: „Wie reich sind die Kolumbianer“ traf über „reiche“ das Thema Demokratie und Wohlstand.
        if tid and staerke < 2 and self.konzept(frage):
            tid = None
        if tid:
            th = self.themen[tid]
            out.update(art="thema", thema=tid, label=th["label_de"], typ=th["typ"], grenze=th["grenze_hinweis"])
            ind = []
            for k in th["konzepte_in_reihenfolge"].split(" | "):
                if not k:
                    continue
                ind += [self.beschreibe(r["indicator_code"], f"{self.konzepte[kk]['label_de']}: {r['rolle']}") for r, kk in self.zeilen(k, ("haupt",))][:3]
            ind += [self.beschreibe(c, r) for c, r in sorted(self.thema_ind[tid], key=lambda x: RANG[x[1]]) if r in ("haupt", "verwandt", "nicht_gleich")][:8]
            out["indikatoren"] = list({i["code"]: i for i in reversed(ind)}.values())[::-1]  # je Code die erste Nennung
            out["tabellen"] = [{"tabelle": t["tabelle"], "rolle": t["rolle"], "auswertung": t["auswertung_filter"], "grenze": t["grenze"]} for t in self.thema_tab[tid]]
            return out
        ko = self.konzept(frage)
        if ko:
            ind, schon = [], set()
            for n, k in enumerate(ko):
                # S8: erstes Konzept bis 6 Codes, weitere bis 3 (bei 3-4 Konzepten), damit jedes sichtbar bleibt
                grenze = 6 if n == 0 or len(ko) <= 2 else 3
                neu = [x for x in self.ordne(k, frage) if x[0]["indicator_code"] not in schon][:grenze]
                schon |= {r["indicator_code"] for r, _ in neu}
                ind += [self.beschreibe(r["indicator_code"], f"{self.konzepte[kk]['label_de']}: {r['rolle']}") for r, kk in neu]
            out.update(art="konzept", thema=None, label=", ".join(self.konzepte[k]["label_de"] for k in ko), grenze="", indikatoren=ind, tabellen=[])
            return out
        out.update(art="volltext", thema=None, label="", grenze="Kein Thema und kein Konzept gefunden. Volltext-Rückfall, Treffer unsicher.",
                   indikatoren=[self.beschreibe(c, "volltext") for c in self.volltext(frage)], tabellen=[])
        return out


def zeige_hintergrund(r):
    if r.get("hintergruende"):
        print("  Mögliche Hintergründe (Hypothesen aus begriffe_zusammenhaenge.csv, keine bewiesene Ursache):")
        for k, label, art, begr in r["hintergruende"]:
            print(f"    - {label} ({art}): {begr}")


def zeige(r):
    print(f"\nFrage: {r['frage']}")
    if r["region"]:
        print("Region/Länder: " + "; ".join(f"{a} = {b} ({n} Länder)" for a, b, n in r["region"]))
    for m in r.get("orte_meldung", []):
        art, wort = m.split(":", 1)
        print(f"ORT {'MEHRDEUTIG' if art == 'mehrdeutig' else 'NICHT ERKANNT'}: „{wort}“" +
              (" – bitte genauer angeben" if art == "mehrdeutig" else " – die Suche kennt nur Staaten und Staatengruppen"))
    print(f"Antwort-Art: {r['art']}" + (f" · {r['label']}" if r["label"] else ""))
    for i in r["indikatoren"]:
        z = f" – {i['name']} ({i['laender']} Länder, {i['von']}–{i['bis']})" if "name" in i else ""
        print(f"  Indikator [{i['rolle']}] {i['code']}{z}")
    for t in r["tabellen"]:
        print(f"  Tabelle [{t['rolle']}] {t['tabelle']}: {t['auswertung']} (Grenze: {t['grenze']})")
    if r["grenze"]:
        print(f"  GRENZE/LÜCKE: {r['grenze']}")
    zeige_hintergrund(r)


def teste(p):
    rows = lies("testfragen.csv")
    ok = 0
    gruppe = defaultdict(lambda: [0, 0])
    for r in rows:
        res = p.suche(r["frage"])
        erwartet = r["erwartet_thema"]
        gefunden = res["thema"] if res["art"] == "thema" else res["art"]
        muss = [x for x in r["muss_enthalten"].split(" | ") if x]
        enth = {i["code"] for i in res["indikatoren"]} | {t["tabelle"] for t in res["tabellen"]}
        regs = {a for a, _, _ in res["region"]}
        fehlt = [m for m in muss if m not in enth]
        reg_erw = [x for x in r["erwartet_region"].split(" | ") if x]
        reg_fehlt = [x for x in reg_erw if x not in regs]
        gut = gefunden == erwartet and not fehlt and not reg_fehlt
        ok += gut
        gruppe[r["herkunft"]][0] += gut
        gruppe[r["herkunft"]][1] += 1
        print(("OK  " if gut else "FEHL") + f" {r['frage'][:62]:62s} -> {gefunden}" + ("" if gut else f" (erwartet {erwartet}; fehlt {fehlt}; Region fehlt {reg_fehlt})"))
    print(f"\n{ok} von {len(rows)} wie erwartet.")
    for h, (g, n) in gruppe.items():
        print(f"  {h}: {g} von {n}")
    print("eingestellt = Wörter wurden auf diese Fragen zugeschnitten (nicht neutral); neutral = Fragen nach dem Bau geschrieben, Erwartung vor dem Lauf festgelegt (ideale Antwort, nicht Ist-Ausgabe).")


if __name__ == "__main__":
    args = sys.argv[1:]
    export = None
    if "--export" in args:
        k = args.index("--export")
        export = args[k + 1]
        del args[k:k + 2]
    pilot = Pilot(export)
    if not args:
        sys.exit('Aufruf: python3 -m ci.suche.suche_pilot "Frage" | --test [--export datei.json]')
    if args[0] == "--test":
        teste(pilot)
    else:
        zeige(pilot.suche(" ".join(args)))
