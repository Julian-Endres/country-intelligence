import os
import psycopg2
import pandas as pd
import argparse
from collections import defaultdict
from dotenv import load_dotenv

load_dotenv()

def get_db_connection():
    return psycopg2.connect(
        host=os.getenv("DB_HOST"),
        database=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        port=os.getenv("DB_PORT")
    )

def setup_source_and_metadata(cur):
    print("Registriere Quelle 'COW'...")
    cur.execute("""
        INSERT INTO sources (name, short_code, url, description)
        VALUES (%s, %s, %s, %s)
        ON CONFLICT (short_code) DO NOTHING
        RETURNING id
    """, ('Correlates of War Project', 'COW',
          'https://correlatesofwar.org',
          'Interstate and intrastate war data 1816–2007'))

    result = cur.fetchone()
    if result:
        source_id = result[0]
    else:
        cur.execute("SELECT id FROM sources WHERE short_code = 'COW'")
        source_id = cur.fetchone()[0]

    print(f"Source ID: {source_id}")

    indicators = [
        ("COW:interstate_wars",  "Interstate Wars Participated",  "count", "History & Collective Memory"),
        ("COW:intrastate_wars",  "Intrastate Wars Participated",  "count", "History & Collective Memory"),
        ("COW:total_wars",       "Total Wars Participated",        "count", "History & Collective Memory"),
        ("COW:battle_deaths",    "Battle Deaths (Interstate Wars)","count", "History & Collective Memory"),
    ]

    for code, name, unit, category in indicators:
        cur.execute("""
            INSERT INTO indicator_metadata (indicator_code, name, unit, source_id, category)
            VALUES (%s, %s, %s, %s, %s)
            ON CONFLICT (indicator_code) DO NOTHING
        """, (code, name, unit, source_id, category))

    return source_id

def main():
    parser = argparse.ArgumentParser(description="COW War Data Loader")
    parser.add_argument("--interstate", help="Pfad zur Inter-StateWarData_v4.0.csv")
    parser.add_argument("--intrastate", help="Pfad zur Intra-StateWarData_v5.1.csv")
    args = parser.parse_args()

    conn = get_db_connection()
    cur = conn.cursor()

    try:
        source_id = setup_source_and_metadata(cur)
        conn.commit()

        # Zentrale COW → iso_numeric Map aus countries.cow_code
        cur.execute("SELECT cow_code, iso_numeric FROM countries WHERE cow_code IS NOT NULL")
        cow_to_iso_map = {row[0]: row[1] for row in cur.fetchall()}


        def ccode_to_iso_numeric(ccode):
            if pd.isna(ccode):
                return None
            return cow_to_iso_map.get(int(ccode))

        total_saved = 0

        # Interstate Wars
        if args.interstate:
            print("Lade Interstate Wars...")
            df = pd.read_csv(args.interstate)

            # Aggregieren: Kriege pro Land pro Jahrzehnt + Battle Deaths
            war_counts = defaultdict(int)
            battle_deaths = defaultdict(int)

            for _, row in df.iterrows():
                ccode = row.get('ccode')
                year = row.get('StartYear1')
                deaths = row.get('BatDeath', 0)

                if pd.isna(ccode) or pd.isna(year):
                    continue

                iso_numeric = ccode_to_iso_numeric(ccode)
                if not iso_numeric:
                    continue

                year_str = str(int(year))
                war_counts[(iso_numeric, year_str)] += 1
                if not pd.isna(deaths) and deaths > 0:
                    battle_deaths[(iso_numeric, year_str)] += int(deaths)

            for (iso_numeric, year_str), count in war_counts.items():
                cur.execute("""
                    INSERT INTO indicators
                        (iso_numeric, indicator_code, source_id, value, time_period, obs_status)
                    VALUES (%s, 'COW:interstate_wars', %s, %s, %s, 'A')
                    ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO NOTHING
                """, (iso_numeric, source_id, float(count), year_str))
                total_saved += 1

            for (iso_numeric, year_str), deaths in battle_deaths.items():
                cur.execute("""
                    INSERT INTO indicators
                        (iso_numeric, indicator_code, source_id, value, time_period, obs_status)
                    VALUES (%s, 'COW:battle_deaths', %s, %s, %s, 'A')
                    ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO NOTHING
                """, (iso_numeric, source_id, float(deaths), year_str))
                total_saved += 1

            conn.commit()
            print(f"Interstate Wars geladen. Total: {total_saved}")

        # Intrastate Wars
        if args.intrastate:
            print("Lade Intrastate Wars...")
            df2 = pd.read_csv(args.intrastate)

            intra_counts = defaultdict(int)

            for _, row in df2.iterrows():
                ccode = row.get('ccode')
                year = row.get('StartYear1')

                if pd.isna(ccode) or pd.isna(year):
                    continue

                iso_numeric = ccode_to_iso_numeric(ccode)
                if not iso_numeric:
                    continue

                year_str = str(int(year))
                intra_counts[(iso_numeric, year_str)] += 1

            for (iso_numeric, year_str), count in intra_counts.items():
                cur.execute("""
                    INSERT INTO indicators
                        (iso_numeric, indicator_code, source_id, value, time_period, obs_status)
                    VALUES (%s, 'COW:intrastate_wars', %s, %s, %s, 'A')
                    ON CONFLICT (iso_numeric, indicator_code, source_id, time_period) DO NOTHING
                """, (iso_numeric, source_id, float(count), year_str))
                total_saved += 1

            conn.commit()
            print(f"Intrastate Wars geladen. Total: {total_saved}")

        print(f"\nFertig! {total_saved} Datenpunkte geladen.")

    except Exception as e:
        conn.rollback()
        print(f"Fehler: {e}")
        raise e
    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    main()
