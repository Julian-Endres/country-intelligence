#!/bin/bash
# ENTWURF (11.12.2026), Laufort: Mac (launchd, täglich 13:20). Muster: scripts/comtrade_abgleich.sh
# Zieht die Rohdaten des Nachladers vom Heimserver und meldet laut, wenn etwas nicht stimmt:
#   - Server nicht erreichbar, rsync oder SSH scheitert
#   - der Dienst nachlader.service steht auf failed
#   - keine Zusammenfassung in den letzten 3 Tagen (Timer läuft nicht) oder eine Quelle mit "fehler"
# Kein --delete: Auf dem Mac wird nie etwas gelöscht. Halbfertige Ordner (*.unfertig) und *.part
# werden nicht übertragen. Ergebnis im Log: logs/nachlader_abgleich.log
# Aufruf von Hand: bash scripts/nachlader_abgleich.sh   (Exit 1 = es gab mindestens einen ALARM)

set -u

if [ -z "${CI_WACH:-}" ]; then
  CI_WACH=1 exec /usr/bin/caffeinate -i /bin/bash "$0" "$@"
fi
REPO="$HOME/Projekte/country-intelligence"
SERVER="${SERVER:-je@koelschensa}"   # nur für den Alarmtest überschreibbar
AUFTRAEGE="$REPO/src/ci/loader/nachlader_auftraege.csv"
LOG="$REPO/logs/nachlader_abgleich.log"
SSH_OPT="-o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=4"
HOST="${SERVER#*@}"
FEHLER=0

mkdir -p "$REPO/logs"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
alarm() {
  log "ALARM $*"
  FEHLER=1
  osascript -e "display notification \"$*\" with title \"Nachlader-Abgleich\"" >> "$LOG" 2>&1 \
    || log "Hinweis: Mitteilung konnte nicht angezeigt werden"
}

log "Start"

VERSUCH=0
until nc -z -G 10 "$HOST" 22 >> "$LOG" 2>&1; do
  VERSUCH=$((VERSUCH + 1))
  if [ "$VERSUCH" -ge 10 ]; then
    log "Server $HOST nach $VERSUCH Versuchen (ca. 5 min) nicht erreichbar"
    break
  fi
  log "Server $HOST nicht erreichbar, Versuch $VERSUCH, neuer Versuch in 30 s"
  sleep 30
done

# 1 Rohdaten je Kürzel aus der Auftragsliste holen (ohne --delete)
KUERZEL=$(tail -n +2 "$AUFTRAEGE" | cut -d, -f1 | grep -E '^[a-z0-9_]+$')
if [ -z "$KUERZEL" ]; then
  alarm "Auftragsliste ohne Kürzel: $AUFTRAEGE"
fi
for K in $KUERZEL; do
  if ! ssh $SSH_OPT "$SERVER" "test -d country-intelligence/data/raw/$K" 2>> "$LOG"; then
    log "$K: auf dem Server noch kein Ordner"
    continue
  fi
  mkdir -p "$REPO/data/raw/$K"
  rsync -a --partial --timeout=120 --exclude '*.unfertig' --exclude '*.part' -e "ssh $SSH_OPT" \
    "$SERVER:country-intelligence/data/raw/$K/" "$REPO/data/raw/$K/" >> "$LOG" 2>&1
  rc=$?
  if [ $rc -ne 0 ]; then
    alarm "rsync $K fehlgeschlagen, Exit $rc"
  else
    log "$K: rsync ok, $(du -sh "$REPO/data/raw/$K" | cut -f1), Ausgaben: $(ls -1 "$REPO/data/raw/$K" | tr '\n' ' ')"
  fi
done

# 2 Dienststatus und letzte Zusammenfassung vom Server
STATUS=$(ssh $SSH_OPT "$SERVER" 'systemctl is-failed nachlader.service; journalctl -u nachlader --since "3 days ago" --no-pager | grep ZUSAMMENFASSUNG | tail -1' 2>> "$LOG")
rc=$?
if [ $rc -ne 0 ] && [ -z "$STATUS" ]; then
  alarm "ssh zum Server fehlgeschlagen, Exit $rc"
else
  ZEILE1=$(printf '%s\n' "$STATUS" | sed -n 1p)
  ZEILE2=$(printf '%s\n' "$STATUS" | sed -n 2p)
  log "Dienst: $ZEILE1"
  if [ "$ZEILE1" = "failed" ]; then
    alarm "Dienst nachlader steht auf failed"
  fi
  if [ -z "$ZEILE2" ]; then
    alarm "keine Zusammenfassung des Nachladers in den letzten 3 Tagen"
  else
    log "Letzte Zusammenfassung: ${ZEILE2#*ZUSAMMENFASSUNG }"
    if printf '%s\n' "$ZEILE2" | grep -q '"fehler"'; then
      alarm "Nachlader: mindestens eine Quelle mit Fehler (Details im Journal auf dem Server)"
    fi
  fi
fi

if [ "$FEHLER" -eq 0 ]; then log "OK"; else log "ENDE mit ALARM"; fi
exit $FEHLER
