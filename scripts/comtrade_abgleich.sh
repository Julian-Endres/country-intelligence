#!/bin/bash
# ENTWURF (03./05.12.2026), Laufort: Mac (launchd, täglich 13:00).
# Zieht die Comtrade-Rohdaten vom Heimserver und meldet laut, wenn etwas nicht stimmt:
#   - rsync scheitert, SSH scheitert (z. B. Tailscale verlangt eine Bestätigung im Browser)
#   - der Abholer-Dienst steht auf failed oder die letzte Zusammenfassung hat fehler > 0
#   - der neueste Ordner in data/raw/comtrade_api ist älter als ein Tag (UTC), obwohl noch Abrufe offen sind
# Kein --delete: Auf dem Mac wird nie etwas gelöscht. Ergebnis im Log: logs/comtrade_abgleich.log
# Aufruf von Hand: bash scripts/comtrade_abgleich.sh   (Exit 1 = es gab mindestens einen ALARM)

set -u

# Wach bleiben (08.12.): launchd startet den Job oft in einem kurzen DarkWake, danach schlief der Mac
# wieder ein und rsync riss nach einer Stunde ab (6./7.12.). caffeinate -i hält den Mac wach, solange
# das Skript läuft. Grenze: Bei zugeklapptem Deckel im Akkubetrieb schläft der Mac trotzdem.
if [ -z "${CI_WACH:-}" ]; then
  CI_WACH=1 exec /usr/bin/caffeinate -i /bin/bash "$0" "$@"
fi
REPO="$HOME/Projekte/country-intelligence"
SERVER="${SERVER:-je@koelschensa}"   # nur für den Alarmtest überschreibbar
ZIEL="$REPO/data/raw/comtrade_api"
LOG="$REPO/logs/comtrade_abgleich.log"
# ServerAlive: eine tote Verbindung fällt nach ca. 60 s auf statt nach einer Stunde (08.12.)
SSH_OPT="-o BatchMode=yes -o ConnectTimeout=20 -o ServerAliveInterval=15 -o ServerAliveCountMax=4"
HOST="${SERVER#*@}"
FEHLER=0

mkdir -p "$ZIEL" "$REPO/logs"

log() { echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG"; }
alarm() {
  log "ALARM $*"
  FEHLER=1
  osascript -e "display notification \"$*\" with title \"Comtrade-Abgleich\"" >> "$LOG" 2>&1 \
    || log "Hinweis: Mitteilung konnte nicht angezeigt werden"
}

log "Start"

# 0 Auf das Netz warten (08.12.: Job lief beim Aufklappen los, bevor WLAN/Tailscale standen)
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

# 1 Rohdaten holen (ohne --delete)
rsync -a --partial --timeout=120 -e "ssh $SSH_OPT" "$SERVER:country-intelligence/data/raw/comtrade_api/" "$ZIEL/" >> "$LOG" 2>&1
rc=$?
if [ $rc -ne 0 ]; then
  alarm "rsync fehlgeschlagen, Exit $rc"
else
  log "rsync ok, $(du -sh "$ZIEL" | cut -f1), $(find "$ZIEL" -type f | wc -l | tr -d ' ') Dateien"
fi

# 2 Dienststatus und letzte Zusammenfassung vom Server
STATUS=$(ssh $SSH_OPT "$SERVER" 'systemctl is-failed comtrade-abholer.service; journalctl -u comtrade-abholer --since "3 days ago" --no-pager | grep ZUSAMMENFASSUNG | tail -1' 2>> "$LOG")
rc=$?
AKTIV=0
OFFEN=""
if [ $rc -ne 0 ]; then
  alarm "ssh zum Server fehlgeschlagen, Exit $rc"
else
  ZEILE1=$(printf '%s\n' "$STATUS" | sed -n 1p)
  ZEILE2=$(printf '%s\n' "$STATUS" | sed -n 2p)
  log "Dienst: $ZEILE1"
  if [ "$ZEILE1" = "failed" ]; then
    alarm "Dienst comtrade-abholer steht auf failed"
  fi
  if [ "$ZEILE1" = "activating" ] || [ "$ZEILE1" = "active" ]; then
    AKTIV=1
    log "Lauf ist gerade aktiv, Altersprüfung entfällt"
  fi
  if [ -z "$ZEILE2" ]; then
    alarm "keine Zusammenfassung der letzten 3 Tage im Journal"
  else
    NFEHLER=$(printf '%s\n' "$ZEILE2" | sed -n 's/.*"fehler": \([0-9]*\).*/\1/p')
    OFFEN=$(printf '%s\n' "$ZEILE2" | sed -n 's/.*"offen": \([0-9]*\).*/\1/p')
    log "Letzte Zusammenfassung: fehler=${NFEHLER:-?} offen=${OFFEN:-?}"
    if [ -z "$NFEHLER" ]; then
      alarm "Zusammenfassung ohne lesbares Feld fehler"
    elif [ "$NFEHLER" -gt 0 ]; then
      alarm "Letzter Lauf mit $NFEHLER fehlgeschlagenen Abrufen (bleiben offen, morgen erneut)"
    fi
  fi
fi

# 3 Alter des neuesten Ordners (Ordnernamen sind UTC-Daten)
if [ "$AKTIV" -eq 0 ] && [ "$OFFEN" != "0" ]; then
  NEUESTER=$(ls -1 "$ZIEL" | grep -E '^[0-9]{4}-[0-9]{2}-[0-9]{2}$' | sort | tail -1)
  GRENZE=$(date -u -v-1d '+%Y-%m-%d')
  if [ -z "$NEUESTER" ]; then
    alarm "kein Datumsordner in data/raw/comtrade_api"
  elif [ "$NEUESTER" \< "$GRENZE" ]; then
    alarm "neuester Ordner $NEUESTER ist älter als $GRENZE (UTC), Timer hat nicht geliefert"
  else
    log "Neuester Ordner: $NEUESTER"
  fi
fi

if [ "$OFFEN" = "0" ]; then
  log "HINWEIS: offen=0, die Abholung ist fertig. Timer auf dem Server und diesen Job abschalten."
fi

if [ "$FEHLER" -eq 0 ]; then log "OK"; else log "ENDE mit ALARM"; fi
exit $FEHLER
