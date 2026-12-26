"""Länder- und Gruppenliste für die Pilot-Suche bauen (06.12.2026, Julian: „gruppen passt, brics passt“).

Aufruf (Shell, Repo-Ordner, venv aktiv):  python3 -m ci.suche.laender_alias --backup ORDNER | --trocken
Liest  src/ci/gemeinsam/laender/stamm/countries.csv (Wahrheit für Länder, 249) und laender_namen_de.txt.
Schreibt reports/suche/pilot/regionen_alias.csv (gleiches Format wie bisher plus Spalten stand, beleg).
Bricht ab bei: fehlendem Backup, ISO3 nicht im Stamm, Land ohne deutschen Namen, doppeltem Alias bei
verschiedenen Ländern, Gruppenmitglied außerhalb des Stamms, falscher Mitgliederzahl.
Alle Gruppen mit fester Mitgliederliste sind Wissen von Claude (Stand siehe Spalte stand), nicht aus einer Datei.
"""
import csv
import sys

from ci.gemeinsam.pfade import REPO_ROOT
from ci.suche.ordner import CODE, WORK

STAMM = REPO_ROOT / "src/ci/gemeinsam/laender/stamm/countries.csv"
TROCKEN = "--trocken" in sys.argv
BACKUP = sys.argv[sys.argv.index("--backup") + 1] if "--backup" in sys.argv else None
if not TROCKEN and not (BACKUP and (WORK / BACKUP / "regionen_alias.csv").exists()):
    sys.exit("ABBRUCH: --backup ORDNER fehlt oder enthält keine regionen_alias.csv (Ordner in reports/suche/pilot/)")

# Historical units (East and West Germany since 12 Dec 2026) have no ISO3 code and are not search aliases.
stamm = {r["iso_code_3"]: r for r in csv.DictReader(open(STAMM, encoding="utf-8", newline="")) if r["kind"] == "current"}
if len(stamm) != 249:
    sys.exit(f"ABBRUCH: Stamm hat {len(stamm)} statt 249 Länder")
fehler = []

# 1) Länder
zeilen, alias_von = [], {}
namen = {}
for z in open(CODE / "laender_namen_de.txt", encoding="utf-8").read().splitlines():
    iso, haupt, rest = z.split("|")
    if iso in namen:
        fehler.append(f"ISO3 doppelt in laender_namen_de.txt: {iso}")
    namen[iso] = [haupt] + [a for a in rest.split(";") if a]
for iso in stamm:
    if iso not in namen:
        fehler.append(f"Land ohne deutschen Namen: {iso} {stamm[iso]['name']}")
for iso in namen:
    if iso not in stamm:
        fehler.append(f"ISO3 nicht im Stamm: {iso}")
for iso, al in namen.items():
    for a in al:
        k = a.lower()
        if k in alias_von and alias_von[k] != iso:
            fehler.append(f"Alias {a!r} für {alias_von[k]} und {iso}")
        alias_von[k] = iso
        zeilen.append({"alias": a, "typ": "land", "bedeutung": stamm[iso]["name"] if a == al[0] else f"{al[0]} (Variante)",
                       "iso3_liste": iso, "anzahl_laender": 1, "stand": "", "beleg": "Stamm countries.csv (ISO3), deutscher Name von Claude", "geprueft": "ja"})

# 2) Gruppen aus dem Stamm (Region, Unterregion), belegt durch die Spalten region und subregion
def stamm_gruppe(feld, wert):
    return sorted(i for i, r in stamm.items() if r[feld] == wert)

G = []  # (alias;alias, bedeutung, iso3-Liste, stand, beleg)
beleg_s = "Stamm countries.csv, Spalte "
for al, f, w in (("Europa", "region", "Europe"), ("Afrika", "region", "Africa"), ("Asien", "region", "Asia"), ("Ozeanien", "region", "Oceania"),
                 ("Amerika;Amerikas", "region", "Americas")):
    G.append((al, f"region = {w}", stamm_gruppe(f, w), "29.11.2026 (Stamm)", beleg_s + f))
for al, w in (("Ostafrika", "Eastern Africa"), ("Zentralafrika", "Middle Africa"), ("Nordafrika", "Northern Africa"),
              ("Südliches Afrika", "Southern Africa"), ("Westafrika", "Western Africa"), ("Karibik", "Caribbean"),
              ("Mittelamerika", "Central America"), ("Nordamerika", "North America"), ("Südamerika", "South America"),
              ("Zentralasien", "Central Asia"), ("Ostasien", "Eastern Asia"), ("Südostasien", "South-Eastern Asia"),
              ("Südasien", "Southern Asia"), ("Westasien", "Western Asia"), ("Mitteleuropa", "Central Europe"),
              ("Osteuropa", "Eastern Europe"), ("Nordeuropa", "Northern Europe"), ("Südosteuropa", "Southeast Europe"),
              ("Südeuropa", "Southern Europe"), ("Westeuropa", "Western Europe"),
              ("Australien und Neuseeland", "Australia and New Zealand"), ("Melanesien", "Melanesia"),
              ("Mikronesien", "Micronesia"), ("Polynesien", "Polynesia")):
    G.append((al, f"subregion = {w}", stamm_gruppe("subregion", w), "29.11.2026 (Stamm)", beleg_s + "subregion"))
# Zentralasien hieß schon so; Stans bleibt als Alias

def liste(s):
    return s.split()

EU = liste("AUT BEL BGR HRV CYP CZE DNK EST FIN FRA DEU GRC HUN IRL ITA LVA LTU LUX MLT NLD POL PRT ROU SVK SVN ESP SWE")
OECD = liste("AUS AUT BEL CAN CHL COL CRI CZE DNK EST FIN FRA DEU GRC HUN ISL IRL ISR ITA JPN KOR LVA LTU LUX MEX NLD NZL NOR POL PRT SVK SVN ESP SWE CHE TUR GBR USA")
NATO = liste("ALB BEL BGR CAN HRV CZE DNK EST FIN FRA DEU GRC HUN ISL ITA LVA LTU LUX MNE NLD MKD NOR POL PRT ROU SVK SVN ESP SWE TUR GBR USA")
AF = [i for i in stamm_gruppe("region", "Africa") if i not in ("REU", "MYT", "SHN", "IOT")]
AFRIKA_SUB = [i for i in stamm_gruppe("region", "Africa") if i not in ("DZA", "EGY", "LBY", "MAR", "TUN", "ESH")]
WESTASIEN = stamm_gruppe("subregion", "Western Asia")
LATAM_GESAMT = sorted(set(["MEX", "CUB", "DOM", "HTI"] + stamm_gruppe("subregion", "Central America") + stamm_gruppe("subregion", "South America")))
W = "Mitgliederliste aus dem Wissen von Claude, nicht aus einer Datei"
G += [
    ("EU;Europäische Union", "Europäische Union", EU, "2025, 27 Mitglieder", W),
    ("G7", "Gruppe der Sieben", liste("CAN FRA DEU ITA JPN GBR USA"), "2025", W),
    ("G20", "G20 (nur die 19 Länder, ohne EU und Afrikanische Union)", liste("ARG AUS BRA CAN CHN FRA DEU IND IDN ITA JPN MEX RUS SAU ZAF KOR TUR GBR USA"), "2025", W),
    ("OECD", "OECD", OECD, "2025, 38 Mitglieder", W),
    ("NATO", "NATO", NATO, "2025, 32 Mitglieder", W),
    ("BRICS", "BRICS Vollmitglieder ohne Saudi-Arabien (dessen Status ist in Quellen uneinheitlich); Stand Julian 06.12.2026: Stand 2025",
     liste("BRA RUS IND CHN ZAF EGY ETH IRN ARE IDN"), "2025, 10 Mitglieder; Saudi-Arabien offen", W + "; Saudi-Arabien in Quellen 2026 uneinheitlich"),
    ("OPEC", "OPEC ohne VAE (Austritt bestätigt, wirksam 01.05.2026)",
     liste("DZA COG GNQ GAB IRN IRQ KWT LBY NGA SAU VEN"), "Okt. 2026, 11 Mitglieder; VAE-Austritt offen", "Websuche 06.12.2026, Quellen uneinheitlich"),
    ("Golfstaaten;Golfkooperationsrat;GCC", "Golf-Kooperationsrat", liste("BHR KWT OMN QAT SAU ARE"), "2025, 6 Mitglieder", W),
    ("Sahel;Sahelzone", "Sahelzone, Kernländer", liste("MRT MLI BFA NER TCD"), "2025, Kernländer; Abgrenzung unscharf", W),
    ("ASEAN", "ASEAN mit Osttimor (11. Mitglied seit 26.10.2025)", liste("BRN KHM IDN LAO MYS MMR PHL SGP THA VNM TLS"), "Okt. 2025, 11 Mitglieder", "Websuche 06.12.2026 (Beitritt Osttimor 26.10.2025)"),
    ("Mercosur", "Mercosur Vollmitglieder (Venezuela suspendiert seit 2016)", liste("ARG BRA PRY URY BOL"), "2025, Bolivien seit Juli 2024", "Websuche 06.12.2026"),
    ("Afrikanische Union;AU", "Afrikanische Union (alle Staaten Afrikas ohne Überseegebiete, mit Westsahara)", AF, "2025, 55 Mitglieder; suspendierte zählen mit", W),
    ("Arabische Liga", "Arabische Liga", liste("DZA BHR COM DJI EGY IRQ JOR KWT LBN LBY MRT MAR OMN PSE QAT SAU SOM SDN SYR TUN ARE YEM"), "2025, 22 Mitglieder", W),
    ("Subsahara-Afrika;Subsahara", "Afrika ohne Nordafrika (Sudan zählt zu Subsahara)", AFRIKA_SUB, "29.11.2026 (Stamm)", beleg_s + "subregion, ohne DZA EGY LBY MAR TUN ESH"),
    ("Gesamt-Lateinamerika;ganz Lateinamerika", "Mexiko, Mittelamerika, Südamerika, Kuba, Dominikanische Republik, Haiti", LATAM_GESAMT, "29.11.2026", W),
    ("Naher Osten;Mittlerer Osten;Nahen Osten;Mittleren Osten", "Westasien ohne Kaukasus und Zypern", [i for i in WESTASIEN if i not in ("ARM", "AZE", "GEO", "CYP")], "29.11.2026", beleg_s + "subregion Western Asia, ohne ARM AZE GEO CYP"),
    ("Maghreb", "Maghreb", liste("DZA LBY MRT MAR TUN"), "2025", W),
    ("Kaukasus", "Südkaukasus", liste("ARM AZE GEO"), "2025", W),
    ("Baltikum;baltische Staaten", "Baltische Staaten", liste("EST LVA LTU"), "2025", W),
    ("Skandinavien", "Skandinavien (ohne Finnland und Island)", liste("DNK NOR SWE"), "2025", W),
    ("Balkan;Balkanstaaten;Balkanländer", "Balkan", liste("ALB BIH BGR HRV MNE MKD ROU SRB SVN GRC"), "2025, Abgrenzung unscharf", W),
    ("Benelux", "Benelux", liste("BEL NLD LUX"), "2025", W),
    ("DACH", "Deutschland, Österreich, Schweiz", liste("DEU AUT CHE"), "2025", W),
    ("Andenländer;Andenstaaten", "Andengemeinschaft", liste("BOL COL ECU PER"), "2025", W),
    ("Visegrád;Visegrád-Staaten", "Visegrád-Gruppe", liste("POL CZE SVK HUN"), "2025", W),
    ("Stans", "Zentralasien (subregion Central Asia)", stamm_gruppe("subregion", "Central Asia"), "29.11.2026", beleg_s + "subregion"),
    ("Lateinamerika", "Lateinamerika-Auswahl (Entscheidung 29.11.): Kolumbien, Peru, Argentinien, Bolivien, Mexiko", liste("COL PER ARG BOL MEX"), "29.11.2026 (Julian)", "docs/ENTSCHEIDUNGEN.md 29.11."),
]
erwartet = {"EU": 27, "OECD": 38, "NATO": 32, "G20": 19, "G7": 7, "Golfstaaten;Golfkooperationsrat;GCC": 6, "Arabische Liga": 22,
            "Afrikanische Union;AU": 55, "ASEAN": 11, "Mercosur": 5, "BRICS": 10, "OPEC": 11}
for al, bed, isos, stand, beleg in G:
    for i in isos:
        if i not in stamm:
            fehler.append(f"Gruppe {al}: ISO3 {i} nicht im Stamm")
    if len(isos) != len(set(isos)):
        fehler.append(f"Gruppe {al}: doppelte Mitglieder")
    key = next((k for k in erwartet if k.split(";")[0] == al.split(";")[0] or k == al), None)
    if key and len(isos) != erwartet[key]:
        fehler.append(f"Gruppe {al}: {len(isos)} Mitglieder statt {erwartet[key]}")
    for a in al.split(";"):
        k = a.lower()
        if k in alias_von:
            fehler.append(f"Gruppenalias {a!r} kollidiert mit Land/Gruppe {alias_von[k]}")
        alias_von[k] = "GRUPPE:" + al
        # geprueft (Julian 11.12.): ja nur bei reiner Stamm-Region/-Unterregion oder Julians Entscheidung; Listen von Claude bleiben nein, bis Julian sie prüft
        gp = "ja" if beleg in (beleg_s + "region", beleg_s + "subregion") or "ENTSCHEIDUNGEN" in beleg else "nein"
        zeilen.append({"alias": a, "typ": "gruppe", "bedeutung": bed, "iso3_liste": " ".join(isos), "anzahl_laender": len(isos), "stand": stand, "beleg": beleg, "geprueft": gp})

# 2b) Einwohnerbezeichnungen im Plural (Julian 11.12.: „ja“), Zuordnung aus dem Wissen von Claude
EINWOHNER = [("Kolumbianer", "COL"), ("Peruaner", "PER"), ("Argentinier", "ARG"), ("Bolivianer", "BOL"), ("Mexikaner", "MEX"), ("Deutsche", "DEU"), ("Brasilianer", "BRA"), ("Chilenen", "CHL"), ("Venezolaner", "VEN"), ("Kubaner", "CUB"), ("US-Amerikaner", "USA"), ("Kanadier", "CAN"), ("Chinesen", "CHN"), ("Japaner", "JPN"), ("Inder", "IND"), ("Russen", "RUS"), ("Franzosen", "FRA"), ("Italiener", "ITA"), ("Spanier", "ESP"), ("Briten", "GBR"), ("Engländer", "GBR"), ("Niederländer", "NLD"), ("Österreicher", "AUT"), ("Schweizer", "CHE"), ("Norweger", "NOR"), ("Dänen", "DNK"), ("Finnen", "FIN"), ("Griechen", "GRC"), ("Türken", "TUR"), ("Ukrainer", "UKR"), ("Australier", "AUS"), ("Nigerianer", "NGA"), ("Ägypter", "EGY"), ("Iraner", "IRN"), ("Afghanen", "AFG"), ("Syrer", "SYR"), ("Pakistaner", "PAK"), ("Indonesier", "IDN"), ("Vietnamesen", "VNM"), ("Philippiner", "PHL"), ("Südafrikaner", "ZAF"), ("Kenianer", "KEN"), ("Äthiopier", "ETH")]
for a2, iso in EINWOHNER:
    k = a2.lower()
    if k in alias_von:
        fehler.append(f"Einwohnerbezeichnung {a2!r} ist schon Alias für {alias_von[k]}")
    if iso not in stamm:
        fehler.append(f"Einwohnerbezeichnung {a2!r}: ISO3 {iso} nicht im Stamm")
    alias_von[k] = iso
    zeilen.append({"alias": a2, "typ": "land", "bedeutung": f"Einwohner ({iso})", "iso3_liste": iso, "anzahl_laender": 1,
                   "stand": "11.12.2026", "beleg": "Einwohnerbezeichnung, Wissen von Claude, Aufnahme Julian 11.12.", "geprueft": "ja"})

# 3) Mehrdeutige Namen (S12, 11.12.2026): Sie liefern kein Land, sondern eine Rückfrage mit den Möglichkeiten.
MEHRDEUTIG = [
    ("Korea", "Nordkorea oder Südkorea", liste("PRK KOR")),
    ("Kongo", "Republik Kongo oder Demokratische Republik Kongo", liste("COG COD")),
]
for a, bed, isos in MEHRDEUTIG:
    k = a.lower()
    if k in alias_von:
        fehler.append(f"Mehrdeutiger Name {a!r} ist schon Alias für {alias_von[k]}")
    alias_von[k] = "MEHRDEUTIG"
    zeilen.append({"alias": a, "typ": "mehrdeutig", "bedeutung": bed, "iso3_liste": " ".join(isos), "anzahl_laender": len(isos),
                   "stand": "11.12.2026", "beleg": "Regel S12 (Rückfrage statt Raten)", "geprueft": "ja"})

if fehler:
    sys.exit("ABBRUCH:\n  " + "\n  ".join(fehler))
print(f"{len([z for z in zeilen if z['typ']=='land'])} Länder-Aliase, {len([z for z in zeilen if z['typ']=='gruppe'])} Gruppen-Aliase, {len([z for z in zeilen if z['typ']=='mehrdeutig'])} mehrdeutige Namen")
if TROCKEN:
    print("Trockenlauf, nichts geschrieben.")
    sys.exit()
with open(WORK / "regionen_alias.csv", "w", encoding="utf-8", newline="") as f:
    w = csv.DictWriter(f, fieldnames=["alias", "typ", "bedeutung", "iso3_liste", "anzahl_laender", "stand", "beleg", "geprueft"])
    w.writeheader()
    w.writerows(zeilen)
print("geschrieben: regionen_alias.csv")
