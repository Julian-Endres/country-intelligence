# Heimserver – Country Intelligence

**Stand:** 23.12.2026 · erste Fassung freigegeben von Julian am 05.12.2026 (CI-218). **Status: in Betrieb bis zur Abwicklung (vorgeschlagen: So 27.12.), danach Pause bis zu einem neuen Standort (Entscheidung 22.12.).** Comtrade und OpenAlex sind fertig geholt. v1.0 ist seit 02.12. erreicht, der Server ist seitdem Teil des Projekts. Grundpflege und Sicherung stehen, die einfache Seite läuft im Tailnet, der Comtrade-Abholer läuft seit 03.12. täglich, der Mac gleicht täglich ab.

**Kurzfassung:** Ein Proxmox-Host mit der Ubuntu-VM DevEnv (`koelschensa`) läuft dauerhaft und ist nur über Tailscale erreichbar. Er zeigt die einfache Projektseite im Tailnet und holt täglich die Comtrade-Rohdaten. Die DB bleibt auf dem Mac. Der Umzug von DB und Projektordner auf den Server ist seit 13.12. verworfen (CI-190). Engpass ist der Arbeitsspeicher.

Adressen, IPs, Tailnet-Name, Benutzer und Zugänge stehen **nicht hier** (öffentliches Repo), sondern in `kontext/privat/HEIMSERVER_2026-11-28.md` (lokal).

## Aufbau

| Teil | Name | Rolle |
|---|---|---|
| Proxmox-Host | `wuendertuete` | Hypervisor, hier wird nicht entwickelt |
| VM 250 „DevEnv“ | `koelschensa` | Ubuntu 26.04.1 LTS, Arbeitsort für das Projekt |
| VM 350 „Windows“ | – | Power BI Desktop (gibt es nur für Windows) für Visualisierung; teilt sich RAM mit DevEnv; startet nicht automatisch |
| Mac | `macbook-air` | heute maßgeblicher Arbeitsort mit der DB |

## Daten (gemessen, mit Datum)

| Was | Wert | Stand, Quelle |
|---|---|---|
| Host-CPU | Intel i5-8265U, 4 Kerne / 8 Threads | 01.12., Statusbericht |
| Host-RAM | 15 GiB gesamt, 2,7 GiB verfügbar; VMs zusammen 13 GiB zugewiesen | 01.12., Statusbericht |
| Host-Kernel | 7.0.14-31-pve | 03.12., `uname -r` |
| DevEnv RAM | 2,5 GiB in Ubuntu, 1,7 GiB verfügbar, Swap 2,8 GiB | 02.12., `free -h` |
| DevEnv Platte | 64 GiB virtuell; `/` 60 GB, 13 % belegt (vergrößert 03.12.) | 03.12., `df -h /` |
| DevEnv Software | Python 3.14.4, git, Tailscale mit SSH, QEMU-Gastagent; Updates vom 03.12. | 02./03.12. |
| Auf DevEnv fehlt | PostgreSQL/psql, docker, node, `claude`-Befehl | 28.11. |
| Host-Speicher | `local` ~68 GiB (nimmt Sicherungen an, vor der ersten Sicherung 57 GiB frei), `local-lvm` ~141 GiB, USB-Stick 15 GiB (65 %, SMART nicht lesbar) | 03.12., `pvesm status` |
| DevEnv Rohdatenplatte | zweite virtuelle Platte 60 GB (`scsi1`, `backup=0`), Label `ci-raw`, eingehängt auf `data/raw`; 6,5 GB belegt, 53 GB frei | 11.12., `df -h data/raw` |
| Host-Speicher `local-lvm` | 141 GiB, 30 % belegt; virtuelle Platten zusammen 224 GiB (überbucht) | 11.12., `pvesm status`, Meldung von `qm set` |
| Sicherung | VM 250 wöchentlich, Sonntag 03:00, auf `local`, die letzten 3 Stände; erste Sicherung 4,0 GB in 71 s, später gemessen 7,5 GB, `local` 27 % belegt | 03.–05.12., `vzdump`, `pvesm status` |

## Zugang
- **Nur über Tailscale**, per Gerätename (`koelschensa`, `wuendertuete`). Die LAN-Adresse wechselt und wird nirgends fest eingetragen, auch nicht für die Weboberfläche (`https://wuendertuete:8006`).
- SSH über Tailscale SSH: `ssh je@koelschensa`, `ssh root@wuendertuete`. Tailscale verlangt zwischendurch eine Bestätigung im Browser.
- Rechte wie auf dem Mac (Entscheidung B, 28.11.): Claude liest und schlägt Befehle vor, alles was einrichtet, schreibt oder Schlüssel ablegt, startet Julian. Jeder Befehl nennt seinen Ort (Shell auf dem Mac, Shell auf `koelschensa`, Proxmox-Host).

## Code und Daten zwischen Mac und Server
- **Code nur vom Mac:** Mac → `git push` → GitHub → `git pull` auf `koelschensa` (Klon unter `~/country-intelligence`, venv dort). Auf dem Server wird kein Code geändert und nichts committet.
- **Was nicht in Git ist** (`.env`, `data/`, `logs/`, `ENTWURF_`-Dateien, gitignorierte Dateien), kommt nur per `scp` auf den Server. Die `.env` auf dem Server enthält nur `COMTRADE_KEY` und `OPENALEX_KEY` (seit 12.12.), keine DB-Zugangsdaten.
- **Daten in Gegenrichtung:** Rohdaten holt der Mac per `rsync` (ohne `--delete`).
- Lose Kopien per `scp` blockieren später ein `git pull`, sobald dieselbe Datei versioniert ist; dann die Kopie auf dem Server entfernen und neu ziehen.

## Rollen
1. **Seite im Tailnet (seit 03.12.):** Die einfache Projektseite liegt unter `~/web/ci-seite` und ist über `tailscale serve` per HTTPS **nur im Tailnet** erreichbar (Gegenprobe ohne Tailscale: nicht erreichbar). Das Paket stellt keine Anfragen nach außen, d3 und Schriften liegen lokal. Aktualisieren vom Mac: `scp -r reports/server/ci-seite je@koelschensa:~/web/`. Öffentlich (`tailscale funnel`) ist nicht vorgesehen.
2. **Use Case 1: Comtrade-Abholer.** Ein systemd-Timer auf `koelschensa` holt die Rohdaten täglich, der Mac zieht sie per `rsync` über Tailscale nach `data/raw/` und lädt in `trade.trade_flows`. Die DB bleibt auf dem Mac. Läuft seit 03.12. (Dienst `comtrade-abholer.service`, Timer täglich 03:30 UTC, `flock`-Sperre, Exit 1 = `failed` = laut). Auf dem Mac läuft täglich 13:00 `scripts/comtrade_abgleich.sh` (launchd): `rsync` ohne `--delete`, Dienststatus, letzte Zusammenfassung, Alter des neuesten Ordners; ein Alarm erscheint als Mitteilung (Alarmtest 05.12. bestanden). Ist `offen=0`, werden Timer und Mac-Job abgeschaltet.
3. **Nachlader (seit 11.12.):** `nachlader.service` mit Timer täglich 04:30 UTC holt neue Ausgaben von Datei-Quellen nach `src/ci/loader/nachlader_auftraege.csv` (Stufe 1: WDI, WGI, CLASS, OGHIST, WorldRiskIndex, GHSL UCDB; seit 12.12. dazu UIS, GII 2026 und HLO mit dem Check-Typ `link`), je Ausgabe ein eigener Ordner unter `data/raw/<kürzel>/`, nichts in eine DB. Erster Lauf 11.12.: 6 Quellen, 640 MB in 11 min, Speicherspitze 648 MB. Der Mac zieht täglich 13:20 mit `scripts/nachlader_abgleich.sh` (launchd) und meldet `failed`, fehlende Zusammenfassung oder Quellenfehler.
4. **OpenAlex-Abholer (seit 12.12., fertig seit 15.12.):** `openalex-abholer.service` mit Timer täglich 05:30 UTC holt Zählungen aus der OpenAlex-API nach `src/ci/loader/openalex_auftraege.csv` nach `data/raw/openalex/<abrufdatum>/<teil>/`, Tageslimit 8.000 Calls, Schlüssel `OPENALEX_KEY` in der `.env`. Der Mac zieht täglich 13:40 mit `scripts/openalex_abgleich.sh` (launchd) und meldet `failed`, `fehler > 0`, fehlende Zusammenfassung oder einen zu alten Ordner.
5. **Umzug der DB auf den Server (CI-190): am 13.12. verworfen,** die DB bleibt auf dem Mac. Früherer Plan zum Nachlesen: der Testballon (Entwurf 29.11.: DB-Kopie `ci_test`, nur lesend, Abnahme per Tabellenzählung) liefert die Belege dafür.

## Fahrplan Autodownloads (Stand 23.12., Berliner Zeit, MEZ = UTC+1)

| Zeit | Dienst | Mac-Abgleich | Status |
|---|---|---|---|
| 04:30 | Comtrade-Abholer, höchstens 490 Abrufe am Tag | 13:00 | fertig: 0 offen, 0 Fehler, 15 GB und 8.981 Dateien auf dem Mac (23.12., 13:00) |
| 05:30 | Nachlader (WDI, WGI, CLASS, OGHIST, WorldRiskIndex, GHSL, UIS, GII 2026, HLO) | 13:20 | alle 9 Quellen auf dem Mac, keine fällig (23.12.). Der Abgleich vom 23.12. brach wegen der Verbindung ab, der vom 22.12. war vollständig |
| 06:30 | OpenAlex-Abholer, höchstens 8.000 Abrufe am Tag | 13:40 | fertig seit 15.12.: 0 offen, 16.289 Dateien auf dem Mac (23.12.) |

Offen: Die Lizenz für Comtrade und OpenAlex steht in keiner Auftragsliste (Lizenzspalte ergänzen, Julian prüft). Alle Abholer schreiben nur Rohdaten; geladen wird erst mit der nächsten DB-Version auf Julians Freigabe. Übersichtsseite: `reports/analysen/ENTWURF_2026-12-12_autodownloads_server.html`.

## Grenzen
- **RAM:** Der Host ist fast voll (2,7 GiB frei, 01.12.). Mehr RAM für DevEnv geht nur auf Kosten der Windows-VM. Für den Abholer reicht DevEnv, für die DB und große Loader eher nicht (**Schätzung**). Für DB, Windows und Power BI gleichzeitig muss mehr RAM in den Host (ob der i5-8265U 32 GB nimmt, ist nicht nachgeschlagen).
- **Sicherung nur auf derselben Platte:** `local` liegt auf der NVMe des Hosts. Das schützt vor einer kaputten VM, nicht vor einer kaputten Platte. Deshalb hält der Server nie die einzige Kopie von irgendetwas; ein Ziel außerhalb des Hosts braucht es spätestens mit dem DB-Umzug.
- **USB-Stick** (SMART nicht lesbar, 65 % voll) taugt nicht als Backup-Ziel.
- **PostgreSQL 18** ist auf Ubuntu 26.04 nicht geprüft (ein Dump von 18 geht nicht in eine ältere Version).
- **Fehler müssen laut sein:** Ein Timer, der still scheitert, verletzt Grundsatz 7. Beim Abholer übernimmt das der Mac-Job (siehe Rollen). Jeder weitere Timer braucht eine Prüfung, die auf dem Mac auffällt.
- **Rohdaten stecken nicht in der VM-Sicherung (seit 11.12.).** Die Platte `scsi1` ist ausgeschlossen, die Rohdaten liegen zusätzlich auf dem Mac. Der leere Ordner unter dem Einhängepunkt ist gesperrt (`chattr +i`): Fehlt die Platte, scheitern die Dienste laut. Ein Neustart mit der neuen Platte ist noch nicht geprüft. `du` auf `data/raw` meldet `lost+found` und endet mit Fehler (harmlos).
- **Wiederherstellen:** VM 250 nur unter einer neuen VM-ID einspielen, nicht über die bestehende VM; ob eine ausgeschlossene Platte dabei erhalten bleibt, ist nicht verlässlich belegt.
- **Thin-Pool überbucht:** `local-lvm` darf nie volllaufen, sonst stehen alle VMs. Mit `pvesm status` im Blick behalten.
- **Alter Rohdaten-Ordner gelöscht (12.12.):** `data/raw.alt` (6,5 GB) wurde nach dem Abgleich vom 12.12. gelöscht. Vorher geprüft: Comtrade- und Nachlader-Abgleich OK, alle 8 Quellordner auf der neuen Platte `/dev/sdb` und auf dem Mac. Systemplatte danach 9,4 statt 16 GB belegt (17 % statt 28 %), `fstrim -v /` gab 12 GiB frei (CI-249). Ob der Thin-Pool `local-lvm` auf dem Host geschrumpft ist, ist mit `pvesm status` noch nicht geprüft.
- **Updates über Tailscale SSH:** Aktualisiert `apt` Tailscale, bricht die Verbindung ab, und `needrestart` bleibt im toten Terminal hängen (Anker 03.12.). Updates daher mit `NEEDRESTART_MODE=a` und in `tmux`.

## Offene Punkte (gehören ins Backlog)
1. ~~Comtrade-Abholer abschalten, sobald `offen=0`~~ Ersetzt 11.12.: Der Abholer läuft weiter mit der Zeile `6_monat_alle_melder` (2.986 fällige Abrufe laut `--plan` am 11.12., rund 6 Tage plus Teilungen). **23.12.: `offen=0`, Abschalten mit der Abwicklung.** Plattenplatz und Sicherung prüfen (siehe Grenzen).
2. ~~CI-190: wo die DB künftig läuft~~ Verworfen am 13.12.: Sie bleibt auf dem Mac.
3. Herkunft der 5 fehlgeschlagenen root-Logins vom 28.11. klären; root-Login per Passwort am Host sperren (`PermitRootLogin prohibit-password`).
4. Windows-VM: Autostart ja oder nein (heute nein).
5. Locale `de_DE.UTF-8` fehlt auf dem Host (nur Warnungen, die Einstellung schickt der Mac mit).

Erledigt: CI-189 Tailscale-Schlüssel (02.12.), Platte vergrößert, Updates, Gastagent, Backup-Job, Kernel-Neustart, Seite im Tailnet, Comtrade-Abholer (alle 03.12.), Mac-Abgleich mit Alarmtest (05.12.).

---
Herkunft: `kontext/privat/proxmox-status.md` (Statusbericht Host, 01.12.), `kontext/privat/HEIMSERVER_2026-11-28.md`, Bestandsaufnahme auf `koelschensa` (02.12.), Einrichtung mit Julian (03.12., Befehle und Ausgaben im Thread „Server-Planung für Datenabzug“, Ablauf in `server/2026-12-03_einrichtung.md` im Projektordner), Entwurf Server-Testballon 29.11., `docs/ENTSCHEIDUNGEN.md` (28.11.; 02.12. „DB v1.0 erreicht“).
