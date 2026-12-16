# Testprotokoll

[Zurück zum README](../README.md)

## Testumgebung

| | |
|---|---|
| Cloud | AWS Academy Learner Lab, us-east-1 |
| Getesteter Stand | Commit `5929e5c` (T1, T3, T8, T9), Commit `073b810` (T2) |
| Browser | TODO |

## Übersicht

| ID | Testfall | Datum | Testperson | Ergebnis |
|---|---|---|---|---|
| T1 | `./deploy.sh` läuft ohne Fehler | 16.12.2026 | Lars Knöpfel | bestanden |
| T2 | Assistent unter `http://<IP>/` | 16.12.2026 | Lars Knöpfel | bestanden |
| T3 | Installation mit ausgegebenen Daten | 16.12.2026 | Lars Knöpfel | bestanden |
| T4 | Port 3306 von aussen nicht erreichbar | TODO | TODO | TODO |
| T5 | Verbindung Web -> DB über private IP | TODO | TODO | TODO |
| T6 | MariaDB lauscht nur auf privater IP | TODO | TODO | TODO |
| T7 | Root-Login (ohne sudo) nur mit richtigem Passwort | TODO | TODO | TODO |
| T8 | Datei hoch- und herunterladen | 16.12.2026 | Lars Knöpfel | bestanden |
| T9 | destroy.sh und erneutes deploy.sh | 16.12.2026 | Lars Knöpfel | bestanden |
| T10 | SSH zur DB von aussen gesperrt | TODO | TODO | TODO |

---

## T1 - Deploy-Skript läuft ohne Fehler

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16 |
| Testperson | Lars Knöpfel |
| Vorgehen | Learner Lab gestartet, Credentials in `~/.aws/credentials` eingetragen, `bash destroy.sh` zum Aufräumen, danach `bash deploy.sh` in Git Bash ausgeführt |
| Erwartet | Skript endet ohne Fehler, gibt URL und DB-Angaben aus |
| Ergebnis | bestanden |

![T1](t1-deploy.png)

*Abbildung T1: Ausgabe von `deploy.sh` mit URL, Security Groups und den Angaben für den Installationsassistenten. Im Hintergrund ist der Assistent unter der ausgegebenen URL bereits erreichbar.*

**Fazit:** Das Skript erstellt Security Groups, DB-Server und Webserver ohne Fehler und wartet, bis Nextcloud antwortet.
**Massnahmen / Empfehlungen:** Keine.

---

## T2 - Assistent unter `http://<IP>/`

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16, 15:19 |
| Testperson | Lars Knöpfel |
| Vorgehen | EC2-Instanz (Ubuntu 24.04, t3.small, Key `vockey`, Port 80 und 22 offen) von Hand gestartet, gekürzte `web.yaml` (Commit `073b810`) als User Data eingefügt, nach ca. 5 Minuten `http://<Public-IP>/` im Browser geöffnet |
| Erwartet | Der Nextcloud-Installationsassistent erscheint direkt unter `/`, nicht die Apache-Standardseite |
| Ergebnis | bestanden |

![T2](t2-assistent.png)

*Abbildung T2: Der Nextcloud-Assistent erscheint direkt unter der IP. Als Datenbank wird MySQL/MariaDB angeboten.*

**Fazit:** `web.yaml` installiert Apache, PHP und Nextcloud 35 ohne Fehler, der VirtualHost zeigt direkt auf Nextcloud.
**Massnahmen / Empfehlungen:** Test mit `deploy.sh` wiederholen, sobald PR #3 gemergt ist (zusammen mit T1). Der Hinweis "Nur MySQL/MariaDB ist verfügbar" ist gewollt, da wir nur `php-mysql` installieren.

---

## T3 - Installation mit ausgegebenen Daten

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16 |
| Testperson | Lars Knöpfel |
| Vorgehen | Nach T1 die ausgegebene URL geöffnet, Administrationskonto gewählt, DB-Benutzer, -Passwort, -Name und private IP des DB-Servers aus der Ausgabe eingetragen, "Installieren" geklickt |
| Erwartet | Installation läuft durch, danach erscheint das Dashboard von Nextcloud |
| Ergebnis | bestanden |

![T3](t3-login.png)

*Abbildung T3: Dashboard von Nextcloud nach der Installation und dem ersten Login.*

**Fazit:** Webserver und DB-Server arbeiten zusammen, die Angaben aus `deploy.sh` stimmen mit `db.yaml` überein.
**Massnahmen / Empfehlungen:** Keine.

---

## T8 - Datei hoch- und herunterladen

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16 |
| Testperson | Lars Knöpfel |
| Vorgehen | In "Dateien" eine PDF-Datei (`M346-Projekt-Nextcloud_2026.pdf`) hochgeladen und wieder gelöscht. Nach dem erneuten Deploy (T9) dieselbe Datei nochmals hochgeladen und über "..." -> "Herunterladen" heruntergeladen |
| Erwartet | Die Datei erscheint nach dem Hochladen in der Liste, lässt sich herunterladen und löschen |
| Ergebnis | bestanden |

![T8 Hochladen](t8-hochladen.png)

*Abbildung T8a: Die hochgeladene PDF-Datei erscheint in den persönlichen Dateien.*

![T8 Löschen](t8-loeschen.png)

*Abbildung T8b: Nach dem Löschen meldet Nextcloud "Datei löschen: Abgeschlossen", die Datei ist nicht mehr in der Liste.*

![T8 Herunterladen](t8-herunterladen.png)

*Abbildung T8c: Die hochgeladene PDF-Datei wird aus Nextcloud heruntergeladen (Download oben rechts im Browser).*

**Fazit:** Hochladen, Herunterladen und Löschen von Dateien funktionieren.
**Massnahmen / Empfehlungen:** Chrome blockiert Downloads über `http://` zuerst als "Unsicherer Download", sie müssen mit "Behalten" erlaubt werden. Mit HTTPS (siehe README, Mögliche Erweiterungen) würde diese Warnung wegfallen.

---

## T9 - destroy.sh und erneutes deploy.sh

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16 |
| Testperson | Lars Knöpfel |
| Vorgehen | Nach T1, T3 und T8 `bash destroy.sh` ausgeführt, direkt danach erneut `bash deploy.sh` |
| Erwartet | Beide Instanzen werden beendet, `db-sg` und `web-sg` gelöscht. Ein erneutes `deploy.sh` läuft danach ohne Fehler durch |
| Ergebnis | bestanden |

![T9 Destroy](t9-destroy.png)

*Abbildung T9a: `destroy.sh` beendet beide Instanzen und löscht zuerst `db-sg`, dann `web-sg`.*

![T9 erneutes Deploy](t9-deploy-erneut.png)

*Abbildung T9b: Direkt nach `destroy.sh` läuft `deploy.sh` erneut ohne Fehler durch und gibt eine neue URL und neue Security Groups aus.*

**Fazit:** `destroy.sh` räumt alles auf, was `deploy.sh` angelegt hat. Das Projekt lässt sich beliebig oft neu aufsetzen (Problem P-08 ist damit gelöst).
**Massnahmen / Empfehlungen:** Die JSON-Ausgabe von `delete-security-group` könnte mit `>/dev/null` ausgeblendet werden, damit die Ausgabe übersichtlicher ist.

---

<!-- Block oben für T4 bis T10 kopieren. Screenshots direkt in docs/ ablegen, z.B. docs/t2-assistent.png -->
