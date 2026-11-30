"""
owid/who_unodc_sipri.py (bis 29.11.2026 load_fsi_gitoc_owid.py)
OWID-CSV-Exporte (Bezugsweg OWID, Werte unter der Quelle des Urhebers): WHO Alkohol/Tabak/Drogen,
UNODC Gefängnis/Mord, SIPRI Militärausgaben. Stand 24.11.2026 (CI-171).
Rohdaten: data/raw/owid/unbekannt/ (pfade.rohdatei("owid", …)).
FSI und GITOC laden seit 25.11.2026 eigene Loader (fsi.py, gitoc.py, CI-177); der tote Altteil
(load_fsi, load_gitoc, Namensliste) ist am 29.11.2026 entfernt (CI-188), Fassung in der git-Historie.
"""

import os
import psycopg2
import pandas as pd
from dotenv import load_dotenv
from ci.gemeinsam.pfade import rohdatei

load_dotenv()

# ── DB ───────────────────────────────────────────────────────────────────────

def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        port=os.getenv("DB_PORT")
    )

# ── Quellen-Definitionen ─────────────────────────────────────────────────────


# ── OWID CSV Definitionen ────────────────────────────────────────────────────

# Regel 24.11.2026 (CI-171, #2): Präfix = Urheber, Bezugsweg OWID steht in indicator_metadata.reference.
# Die Werte gehören zur Quelle des Urhebers ("source"), nicht zu OWID_SOCIAL.
# Nicht mehr geladen (bewusst, 24.11.):
#   migration_stock, urban_share, youth_unemployment -> direkt über WB (SM.POP.TOTL, SP.URB.TOTL.IN.ZS, SL.UEM.1524.ZS)
#   poverty_3_day -> deprecated, Doppelung zu WB:SI.POV.DDAY (#8)
OWID_FILES = [
    {"path": str(rohdatei("owid", "owid_alcohol_consumption_per_capita.csv")), "value_col": "Alcohol consumption",
     "indicator_code": "WHO:alcohol_per_capita", "source": "WHO",
     "name": "Alcohol Consumption per Capita", "unit": "liters of pure alcohol per capita (15+)", "category": "Health, Body & Behavior"},
    {"path": str(rohdatei("owid", "owid_alcohol_binge_drinking.csv")),
     "value_col": "Alcohol, heavy episodic drinking (15+), drinkers only, past 30 days (%) - Sex: both sexes",
     "indicator_code": "WHO:binge_drinking", "source": "WHO",
     "name": "Binge Drinking Prevalence (15+)", "unit": "%", "category": "Health, Body & Behavior"},
    {"path": str(rohdatei("owid", "owid_tobacco_prevalence.csv")),
     "value_col": "Age-standardized prevalence of current tobacco use among persons aged 15 years and older, by sex (%) - Both sexes",
     "indicator_code": "WHO:tobacco_prevalence", "source": "WHO",
     "name": "Tobacco Use Prevalence (15+)", "unit": "%", "category": "Health, Body & Behavior"},
    {"path": str(rohdatei("owid", "owid_drug_deaths_who.csv")),
     "value_col": "Total deaths from mental and substance use disorders among both sexes",
     "indicator_code": "WHO:drug_deaths", "source": "WHO",
     "name": "Deaths from Substance Use Disorders", "unit": "deaths", "category": "Health, Body & Behavior"},
    {"path": str(rohdatei("owid", "owid_prison_population_rate.csv")), "value_col": "Prison population rate",
     "indicator_code": "UNODC:prison_rate", "source": "UNODC",
     "name": "Prison Population Rate (per 100k)", "unit": "per 100k", "category": "Politics & Governance"},
    {"path": str(rohdatei("owid", "owid_prison_occupancy_capacity.csv")), "value_col": "Prison capacity percent",
     "indicator_code": "UNODC:prison_occupancy", "source": "UNODC",
     "name": "Prison Occupancy Rate (% of capacity)", "unit": "%", "category": "Politics & Governance"},
    {"path": str(rohdatei("owid", "owid_homicide_rate.csv")), "value_col": "Homicide rate per 100,000 population",
     "indicator_code": "UNODC:homicide_rate", "source": "UNODC",
     "name": "Homicide Rate (per 100k)", "unit": "per 100k", "category": "Politics & Governance"},
    {"path": str(rohdatei("owid", "owid_homicide_count.csv")), "value_col": "Homicides",
     "indicator_code": "UNODC:homicide_count", "source": "UNODC",
     "name": "Homicide Count", "unit": "count", "category": "Politics & Governance"},
    # SIPRI über OWID: Code in der DB heißt SIPRI:milex_gdp (nicht OWID_SOCIAL:military_expenditure)
    {"path": str(rohdatei("owid", "sipri_military_expenditure.csv")), "value_col": "Military expenditure (% of GDP)",
     "indicator_code": "SIPRI:milex_gdp", "source": "SIPRI",
     "name": "Military Expenditure (% of GDP)", "unit": "% of GDP", "category": "Politics & Governance"},
]



# ── Helpers ──────────────────────────────────────────────────────────────────


def existing_source_id(cur, short_code):
    """Quelle muss schon existieren (WHO, UNODC, SIPRI). Kein stilles Anlegen."""
    cur.execute("SELECT id FROM sources WHERE short_code = %s", (short_code,))
    row = cur.fetchone()
    if not row:
        raise RuntimeError(f"Quelle {short_code} fehlt in sources – Abbruch, nichts anlegen")
    return row[0]

def ensure_indicator(cur, code, name, unit, source_id, category):
    cur.execute("""
        INSERT INTO indicator_metadata (indicator_code, name, unit, source_id, category)
        VALUES (%s, %s, %s, %s, %s)
        ON CONFLICT (indicator_code) DO NOTHING
    """, (code, name, unit, source_id, category))

def insert_value(cur, iso_numeric, indicator_code, source_id, value, year):
    cur.execute("""
        INSERT INTO indicators (iso_numeric, indicator_code, source_id, value, time_period, obs_status)
        VALUES (%s, %s, %s, %s, %s, 'A')
        ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO NOTHING
    """, (iso_numeric, indicator_code, source_id, float(value), str(year)))

# ── Loaders ──────────────────────────────────────────────────────────────────

def load_owid_csvs(cur, conn, country_map_iso3):
    total = 0
    for cfg in OWID_FILES:
        path = cfg["path"]
        if not os.path.exists(path):
            raise FileNotFoundError(f"OWID-Datei fehlt: {path}")
        source_id = existing_source_id(cur, cfg["source"])

        ensure_indicator(cur, cfg["indicator_code"], cfg["name"], cfg["unit"], source_id, cfg["category"])

        df = pd.read_csv(path, low_memory=False)   # Lesefehler -> Abbruch, nicht still weiter

        value_col = cfg["value_col"]
        if value_col not in df.columns:
            raise KeyError(f"Spalte nicht gefunden: {value_col} in {path}")

        count = 0
        for _, row in df.iterrows():
            iso3 = str(row.get("Code", "")).upper().strip()
            if len(iso3) != 3 or iso3 == "NAN":
                continue
            iso_numeric = country_map_iso3.get(iso3)
            if not iso_numeric:
                continue
            year = row.get("Year")
            value = row.get(value_col)
            if pd.isna(year) or pd.isna(value):
                continue
            try:
                year_int = int(float(year))
                if year_int < 1800 or year_int > 2030:
                    continue
            except:
                continue
            insert_value(cur, iso_numeric, cfg["indicator_code"], source_id, value, year_int)
            count += 1

        conn.commit()
        print(f"  ✅ {cfg['name']}: {count} Datenpunkte")
        total += count

    return total



# ── Main ─────────────────────────────────────────────────────────────────────

def main():
    conn = get_db_connection()
    cur = conn.cursor()

    try:
        # Ländercodes laden
        cur.execute("SELECT iso_numeric, iso_code_3, name FROM countries")
        rows = cur.fetchall()
        country_map_iso3 = {row[1]: row[0] for row in rows}

        print("\n=== OWID-Bezug (WHO, UNODC, SIPRI) ===")
        total_owid = load_owid_csvs(cur, conn, country_map_iso3)

        grand_total = total_owid
        print(f"\n{'='*50}")
        print(f"✅ GESAMT: {grand_total:,} Datenpunkte geladen")

    except Exception as e:
        conn.rollback()
        print(f"Fehler: {e}")
        raise e
    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    main()
