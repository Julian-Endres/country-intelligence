#!/bin/bash
# DB-Backup: pg_dump -> ../country-intelligence-backups/ (neben dem Repo, seit 29.11.2026) -> Kopie nach CountryIntelligence/backups (Drive für Desktop). Backlog #30.
# Bricht bei jedem Fehler laut ab (kein stilles Weitermachen). Löscht nichts.
# Rohdaten (data/raw, 6,6 GB) sind NICHT enthalten: eigenes Archiv nach dem Umzug (#138).
#
# Aufruf (Shell auf dem Mac, Repo-Wurzel):   bash scripts/backup_drive.sh
# Zeitplan: scripts/launchd/de.julian.ci-backup.plist (siehe Kopf dort).

set -euo pipefail

# Wach bleiben (08.12.): Am 6.12. schlief der Mac 2 Minuten nach dem Kopieren wieder ein, Drive für Desktop
# brach den Upload ab ("UNAVAILABLE_WHILE_OFFLINE"), online blieb eine Datei mit 0 Bytes.
# caffeinate -i hält den Mac wach, solange das Skript läuft, einschließlich der Upload-Wartezeit unten.
if [ -z "${CI_WACH:-}" ]; then
  CI_WACH=1 exec /usr/bin/caffeinate -i /bin/bash "$0" "$@"
fi

REPO="$(cd "$(dirname "$0")/.." && pwd)"
DB="country_intelligence"
LOG="$REPO/logs/backup.log"
BACKUPS="${CI_BACKUPS:-$(dirname "$REPO")/country-intelligence-backups}"
mkdir -p "$REPO/logs"
exec > >(tee -a "$LOG") 2>&1

# Laut scheitern (23.12.): Am 20.12. lief PostgreSQL nicht, der Fehler stand nur im Log, übrig blieb ein Dump mit 0 Bytes.
# Jeder Abbruch zeigt jetzt eine Mac-Mitteilung (wie comtrade_abgleich.sh). Ausschalten des Macs fängt das nicht ab.
melde_abbruch() {
  rc=$?
  if [ "$rc" -ne 0 ]; then
    echo "=== ABBRUCH, Exit $rc ($(date '+%Y-%m-%d %H:%M:%S'))"
    osascript -e "display notification \"DB-Backup gescheitert (Exit $rc), siehe logs/backup.log\" with title \"DB-Backup\"" \
      || echo "Hinweis: Mitteilung konnte nicht angezeigt werden"
  fi
}
trap melde_abbruch EXIT
trap 'exit 143' TERM HUP INT

echo "=== Backup $(date '+%Y-%m-%d %H:%M:%S')"
if [ ! -d "$BACKUPS" ]; then
  echo "FEHLER: Backup-Ordner fehlt: $BACKUPS (wird nicht still angelegt)" >&2
  exit 1
fi

# Drive-Ordner finden: Ordner "CountryIntelligence" in Drive für Desktop (versteckte Ordner wie .Encrypted ausgenommen). Wenn es nicht genau einen gibt:
# abbrechen, nicht raten. Bei Bedarf fest eintragen: CI_DRIVE="/…/CountryIntelligence"
CI_DRIVE="${CI_DRIVE:-}"
if [ -z "$CI_DRIVE" ]; then
  kandidaten=()
  for wurzel in "$HOME"/Library/CloudStorage/GoogleDrive-* /Volumes/GoogleDrive* "$HOME/Google Drive"*; do
    [ -d "$wurzel" ] || continue
    while IFS= read -r d; do kandidaten+=("$d"); done \
      < <(find "$wurzel" -maxdepth 3 -type d -name CountryIntelligence -not -path "*/.*")
  done
  anzahl=${#kandidaten[@]}
  if [ "$anzahl" -ne 1 ]; then
    echo "FEHLER: $anzahl Ordner 'CountryIntelligence' in Drive gefunden, erwartet genau 1. CI_DRIVE oben fest eintragen." >&2
    [ "$anzahl" -gt 0 ] && printf '  %s\n' "${kandidaten[@]}" >&2
    echo "Gesucht unter: ~/Library/CloudStorage/GoogleDrive-*, /Volumes/GoogleDrive*, ~/Google Drive*" >&2
    exit 1
  fi
  CI_DRIVE="${kandidaten[0]}"
fi
if [ ! -d "$CI_DRIVE" ] || [ "$(basename "$CI_DRIVE")" != "CountryIntelligence" ]; then
  echo "FEHLER: CI_DRIVE ist kein vorhandener Ordner namens CountryIntelligence: $CI_DRIVE" >&2
  ls -ld "$CI_DRIVE" >&2 || true   # zeigt den echten Grund (z. B. Operation not permitted)
  exit 1
fi
ZIEL="$CI_DRIVE/backups"
mkdir -p "$ZIEL"

PG_DUMP="$(command -v pg_dump)" || { echo "FEHLER: pg_dump nicht im PATH" >&2; exit 1; }
echo "pg_dump: $PG_DUMP ($("$PG_DUMP" --version))"

# Läuft PostgreSQL? Nach einem Neustart kann eine alte postmaster.pid den Start verhindern (19./20.12.).
if ! pg_isready -d "$DB"; then
  echo "FEHLER: PostgreSQL nimmt keine Verbindung an. Prüfen: brew services list" >&2
  exit 1
fi

DATEI="$BACKUPS/db_backup_$(date +%Y%m%d).dump"
if [ -e "$DATEI" ]; then
  DATEI="$BACKUPS/db_backup_$(date +%Y%m%d_%H%M).dump"
fi

# Erst unter .unfertig schreiben: Ein Dump mit dem Namen *.dump ist damit immer vollständig und geprüft.
UNFERTIG="$DATEI.unfertig"
"$PG_DUMP" -Fc -d "$DB" -f "$UNFERTIG"

# Kontrolle: Datei lesbar und nicht verdächtig klein (letzte Dumps ca. 150 MB).
GROESSE=$(stat -f %z "$UNFERTIG")
EINTRAEGE=$(pg_restore -l "$UNFERTIG" | grep -c " TABLE DATA ")
echo "Dump: $UNFERTIG, $GROESSE Bytes, $EINTRAEGE Tabellen mit Daten"
if [ "$GROESSE" -lt 100000000 ]; then
  echo "FEHLER: Dump kleiner als 100 MB – nicht nach Drive kopiert, bitte ansehen." >&2
  exit 1
fi
mv -n "$UNFERTIG" "$DATEI"
[ ! -e "$UNFERTIG" ] || { echo "FEHLER: $DATEI gibt es schon, Dump bleibt unter $UNFERTIG" >&2; exit 1; }
echo "Geprüft und umbenannt: $DATEI"

cp "$DATEI" "$ZIEL/"
KOPIE="$ZIEL/$(basename "$DATEI")"
[ "$(stat -f %z "$KOPIE")" -eq "$GROESSE" ] || { echo "FEHLER: Kopie in Drive hat andere Größe" >&2; exit 1; }
echo "Kopie: $KOPIE"

# Kein Auflisten des Drive-Ordners: macOS verweigert es Hintergrundprozessen (launchd), Kopieren per Pfad geht.
# Ob die Datei online angekommen ist, zeigt Drive selbst (Ordner CountryIntelligence/backups).
# Drive lädt nach dem cp im Hintergrund hoch. Das Skript wartet wach, damit der Upload fertig werden kann
# (216 MB brauchen über langsames Netz mehrere Minuten). Wartezeit in Sekunden über CI_UPLOAD_WACH, 0 = nicht warten.
UPLOAD_WACH="${CI_UPLOAD_WACH:-1800}"
echo "Warte $UPLOAD_WACH s wach auf den Drive-Upload ($(date '+%H:%M:%S'))"
sleep "$UPLOAD_WACH" & wait $!   # wait statt sleep im Vordergrund: Ein Abbruch wird sofort gemeldet
echo "Ob die Datei online vollständig ist, zeigt nur Drive selbst: Größe von $(basename "$DATEI") prüfen ($GROESSE Bytes)."
echo "=== fertig"
