# Nextcloud auf AWS - M346 Projekt

<!-- Hinweis fürs Team: Kommentare wie dieser werden auf GitHub nicht angezeigt. Ersetzt alle TODO und löscht die Kommentare vor der Abgabe. -->

| | |
|---|---|
| Modul | M346 Cloudlösungen konzipieren und realisieren |
| Schule | GBS St.Gallen |
| Team | Iago Garcia Bärtsch, Lars Knöpfel, Leandra Gut |
| Lehrperson | Oliver Lux |
| Abgabe | 16.12.2026 |

Dieses Repository installiert [Nextcloud](https://nextcloud.com/de/) (Community, Archiv-Variante) automatisiert in der AWS Cloud. Webserver und Datenbank laufen auf getrennten EC2-Instanzen. Nach dem Ausführen von `deploy.sh` erscheint unter der ausgegebenen URL der Installationsassistent.

## Aufbau des Repos

```text
README.md            Hauptdokumentation (dieses Dokument)
deploy.sh            erstellt Webserver, DB-Server und Security Groups in AWS
destroy.sh           löscht alles wieder
web.yaml             Cloud-Init für den Webserver (Apache, PHP, Nextcloud)
db.yaml              Cloud-Init für den DB-Server (MariaDB, mit Platzhaltern)
docs/
  testprotokoll.md   Testfälle T1-T10 mit Screenshots
  problem-log.md     alle Probleme mit Ursache und Lösung
  commit-konvention.md
  *.png              Screenshots und Diagramme
.gitignore           verhindert, dass Schlüssel und Passwörter ins Repo kommen
.gitattributes       erzwingt LF-Zeilenenden für .sh und .yaml
```

## Inhalt

1. [Schnellstart](#1-schnellstart)
2. [Architektur](#2-architektur)
3. [Inbetriebnahme im Detail](#3-inbetriebnahme-im-detail)
4. [Konfiguration](#4-konfiguration)
5. [Tests](#5-tests)
6. [Probleme und Lösungen](#6-probleme-und-lösungen)
7. [Projektorganisation](#7-projektorganisation)
8. [Reflexion](#8-reflexion)
9. [Quellen](#9-quellen)

---

## 1. Schnellstart

1. Learner Lab starten, unter "AWS Details" -> "AWS CLI" -> "Show" den Block nach `~/.aws/credentials` kopieren (Details: [3.1](#31-voraussetzungen)).
2. In Git Bash, WSL, macOS oder Linux:

```bash
git clone https://github.com/pm5rpj5mws-cpu/M346-Projekt.git
cd M346-Projekt
./deploy.sh
```

3. Nach ca. 5-8 Minuten gibt das Skript die URL und die Angaben für den Installationsassistenten aus (auch gespeichert in `zugangsdaten.txt`).
4. URL im Browser öffnen (`http://`, nicht `https://`) und den Assistenten mit diesen Angaben ausfüllen ([3.3](#33-installationsassistent-ausfüllen)).
5. Aufräumen: `./destroy.sh`

## 2. Architektur

<!-- Diagramm anpassen, falls ihr etwas ändert. Legende nicht vergessen (C4). -->

```mermaid
flowchart LR
    U[Browser] -- "HTTP :80" --> W
    subgraph AWS["AWS us-east-1 - Default VPC"]
        W["EC2 Webserver<br/>Apache + PHP + Nextcloud"]
        D["EC2 DB-Server<br/>MariaDB"]
        W -- "3306 private IP" --> D
    end
```

*Abbildung 1: Der Browser erreicht nur den Webserver über Port 80. Der Webserver verbindet sich über die private IP mit dem DB-Server, der von aussen nicht erreichbar ist.*

| Komponente | Wahl | Begründung |
|---|---|---|
| Region | us-east-1 | Standardregion des AWS Academy Learner Lab, andere Regionen sind dort eingeschränkt |
| Betriebssystem | Ubuntu 24.04 LTS | Langzeitsupport bis 2029, bringt PHP 8.3 und MariaDB 10.11 mit, die Nextcloud verlangt |
| Webserver | EC2 TODO-Typ, Apache, PHP TODO-Version | TODO |
| Datenbank | EC2 TODO-Typ, MariaDB 10.11 | Version aus Ubuntu 24.04, erfüllt die Mindestanforderung von Nextcloud |
| Automatisierung | Bash, AWS CLI, Cloud-Init | Im Unterricht behandelt, ohne zusätzliche Software nutzbar. Cloud-Init richtet die Server beim ersten Start ohne Login ein |

### 2.1 Netzwerk und Security Groups

| Security Group | Eingehend | Quelle | Zweck |
|---|---|---|---|
| sg-web | TCP 80 | 0.0.0.0/0 | Nextcloud im Browser |
| sg-web | TCP 22 | 0.0.0.0/0 | Administration und Fehlersuche (Login nur mit Key, kein Passwort) |
| sg-db | TCP 3306 | sg-web | Nur Webserver darf auf DB |
| sg-db | TCP 22 | sg-web | SSH zur DB nur über den Webserver |

### 2.2 Ablauf deploy.sh

TODO nummerierte Liste der 8 Schritte

### 2.3 Entscheidungen

| Entscheidung | Alternativen | Begründung |
|---|---|---|
| Apache statt Nginx | Nginx | Von Nextcloud offiziell dokumentiert, `.htaccess`-Dateien von Nextcloud funktionieren direkt |
| MariaDB statt MySQL | MySQL, PostgreSQL | Von Nextcloud empfohlen, direkt als Ubuntu-Paket installierbar |
| DB-User `'nextcloud'@'%'` | nur IP des Webservers | `db.yaml` bleibt ohne Platzhalter und damit einfach. Der Zugriff wird über die Security Group auf den Webserver beschränkt |
| Feste Nextcloud-Version 35 | `latest` | Jedes Deploy installiert dieselbe Version. `latest` könnte eine neue Version mit anderen Anforderungen bringen |
| Feste Zone us-east-1a | beliebige Zone | Nicht jede Zone bietet die t3-Instanztypen an (z.B. us-east-1e) |

## 3. Inbetriebnahme im Detail

### 3.1 Voraussetzungen

| Voraussetzung | Prüfen mit |
|---|---|
| AWS Academy Learner Lab gestartet (Punkt bei "AWS" grün) | - |
| AWS CLI v2 installiert | `aws --version` |
| Credentials aus "AWS Details" in `~/.aws/credentials` | `aws sts get-caller-identity` |
| Bash: Git Bash, WSL, macOS oder Linux (nicht PowerShell) | `bash --version` |
| `ssh`, `openssl`, `curl` (bei Git Bash dabei) | `ssh -V`, `openssl version` |

Region und alle IDs ermittelt das Skript selbst, es muss nichts angepasst werden.

### 3.2 Installation

1. TODO Schritt
2. TODO Schritt

<!-- Screenshot der Skript-Ausgabe einfügen -->
![Ausgabe deploy.sh](docs/deploy-ausgabe.png)

*Abbildung 2: TODO*

### 3.3 Installationsassistent ausfüllen

| Feld im Assistenten | Wert |
|---|---|
| Administrator-Konto | frei wählbar |
| Datenverzeichnis | Standard lassen (`/var/www/nextcloud/data`) |
| Datenbank | MySQL/MariaDB |
| Datenbank-Benutzer | `nextcloud` |
| Datenbank-Passwort | siehe `db.yaml` |
| Datenbank-Name | `nextcloud` |
| Datenbank-Host | aus Skript-Ausgabe (private IP) |

### 3.4 Abbau

TODO `./destroy.sh` beschreiben.

## 4. Konfiguration

### 4.1 Webserver

<!-- Was macht web.yaml und warum? Tabelle Was / Wie / Warum. -->

TODO

### 4.2 Datenbank

Der DB-Server wird beim ersten Start per Cloud-Init mit [`db.yaml`](db.yaml) eingerichtet. Die Datei enthält keine Platzhalter, `deploy.sh` übergibt sie unverändert als User-Data.

| Was | Wie | Warum |
|---|---|---|
| MariaDB installieren | `packages: mariadb-server` | Kompatible Datenbank für Nextcloud |
| Nur interne IP | Private IP mit `hostname -I` auslesen und als `bind-address` in die eigene Datei `99-ip.cnf` schreiben | Standard ist `127.0.0.1`, dann kommt der Webserver nicht hin. So lauscht MariaDB nur im internen Netz. `99-` wird als letzte Datei gelesen und überschreibt den Standard |
| Datenbank | `CREATE DATABASE nextcloud` | Hier speichert Nextcloud seine Daten |
| DB-User | `'nextcloud'@'%'` mit `GRANT ALL` auf `nextcloud.*` | Eigener User statt root, nur Rechte auf die eigene Datenbank |
| Root-Passwort | `ALTER USER 'root'@'localhost' IDENTIFIED BY ...` als letzter Befehl | Root mit sicherem Passwort. Muss zuletzt kommen, weil danach jeder `mysql`-Befehl als root ein Passwort braucht |

Prüfen auf dem DB-Server:

```bash
sudo cloud-init status --wait                    # status: done
sudo ss -tlnp | grep 3306                        # zeigt die private IP, nicht 0.0.0.0
mysql -u root -p -e "SHOW DATABASES;"            # nur mit Root-Passwort möglich
```

### 4.3 Sicherheit

| Massnahme | Umsetzung |
|---|---|
| DB nur intern erreichbar | MariaDB lauscht nur auf der privaten IP (`bind-address`), Security Group lässt Port 3306 nur vom Webserver zu |
| Root-Passwort | Langes Passwort, per `ALTER USER` in `db.yaml` gesetzt |
| Keine Secrets im Repo | `.gitignore` schliesst `*.pem` und `zugangsdaten.txt` aus. Ausnahme: die DB-Passwörter in `db.yaml` (siehe unten) |

Wir haben die Datenbank bewusst so einfach wie möglich gehalten. Dafür nehmen wir folgende Nachteile in Kauf:

| Vereinfachung | Nachteil | Wie wir es absichern |
|---|---|---|
| DB-User `'nextcloud'@'%'` (von jedem Rechner) statt nur von der IP des Webservers | Der User ist nicht auf einen Rechner beschränkt | Security Group der DB lässt Port 3306 nur vom Webserver zu |
| Passwörter fest in `db.yaml` statt bei jedem Deploy neu erzeugt | Passwörter sind im öffentlichen Repo sichtbar und bei jedem Deploy gleich | Für ein Schulprojekt mit kurzlebigen Instanzen akzeptiert. Im echten Betrieb würden wir sie in `deploy.sh` zufällig erzeugen (z.B. `openssl rand`) |
| Keine Nextcloud-Feineinstellungen (z.B. `READ-COMMITTED`) | Nextcloud zeigt evtl. eine Warnung in der Verwaltung | Nextcloud läuft trotzdem, kann als Erweiterung nachgerüstet werden |

## 5. Tests

Übersicht, Details und Screenshots in [docs/testprotokoll.md](docs/testprotokoll.md).

## 6. Probleme und Lösungen

Alle Probleme mit Ursache, Lösung und Begründung: [docs/problem-log.md](docs/problem-log.md)

## 7. Projektorganisation

### 7.1 Aufgabenverteilung

| Person | Aufgaben | Zeitaufwand |
|---|---|---|
| Iago Garcia Bärtsch | db.yaml, Organisation, Abgabe, Doku Architektur und Datenbank | 3 h (Stand 09.12.) |
| Lars Knöpfel | web.yaml, Test durch Lehrperson vorbereiten, Doku Webserver | 3 h (Stand 09.12.) |
| Leandra Gut | deploy.sh, destroy.sh, Tests T1-T10, Problem-Log | 3 h (Stand 09.12.) |

### 7.2 Zeitjournal

| Datum | Dauer | Wer | Tätigkeit |
|---|---|---|---|
| 09.12.2026 | 90 min | alle | Projektauftrag und Bewertungskriterien lesen, in AWS und Nextcloud einlesen |
| 09.12.2026 | 30 min | alle | Aufgaben als To-dos erfassen und verteilen |
| 09.12.2026 | 60 min | Iago Garcia Bärtsch | Repo-Struktur, db.yaml und README (Datenbank) erstellen |
| 09.12.2026 | 60 min | Lars Knöpfel | web.yaml erstellen |
| 09.12.2026 | 60 min | Leandra Gut | deploy.sh und destroy.sh erstellen |

### 7.3 Git-Workflow

- Branch-Regel: kein direkter Push auf `main`, Merge nur über Pull Request mit 1 Review
- Branch-Namen: `feature/...`, `fix/...`, `docs/...`, `test/...`

### 7.4 Commit-Konvention

`<typ>(<bereich>): <beschreibung>` nach [Conventional Commits](https://www.conventionalcommits.org/de/). Vollständige Regeln und Beispiele: [docs/commit-konvention.md](docs/commit-konvention.md)

| Typ | Bedeutung |
|---|---|
| feat | neue Funktion |
| fix | Fehlerbehebung (mit Problem-ID) |
| docs | Dokumentation |
| test | Tests |
| refactor | Umbau ohne neue Funktion |
| chore | Sonstiges |

Bereiche: `web`, `db`, `deploy`, `readme`, `test`, `log`, `git`

## 8. Reflexion

### Zielerreichung

| Ziel aus dem Auftrag | Erreicht | Bemerkung |
|---|---|---|
| Service in der Cloud funktionstüchtig | TODO | TODO |
| Infrastructure as Code, einfache Inbetriebnahme | TODO | TODO |
| Doku in Markdown im Repo | TODO | TODO |
| Testfälle mit Screenshots | TODO | TODO |

### Was gut lief

TODO

### Was wir anders machen würden

TODO

### Persönliche Reflexion

#### Iago Garcia Bärtsch
TODO

#### Lars Knöpfel
TODO

#### Leandra Gut
TODO

### Mögliche Erweiterungen

- HTTPS mit eigener Domain und Let's Encrypt
- Elastic IP, damit die Adresse nach einem Neustart gleich bleibt
- DB-Passwörter bei jedem Deploy zufällig erzeugen statt fest in `db.yaml`

## 9. Quellen

- [Nextcloud Admin Manual - Installation on Linux](https://docs.nextcloud.com/server/latest/admin_manual/installation/source_installation.html)
- [Nextcloud Systemanforderungen](https://docs.nextcloud.com/server/latest/admin_manual/installation/system_requirements.html)
- [Cloud-Init Dokumentation](https://cloudinit.readthedocs.io/)
- [AWS CLI Referenz EC2](https://docs.aws.amazon.com/cli/latest/reference/ec2/)
- KI-Tools zur Unterstützung bei Erklärungen und Vorlagen (im Projekt erlaubt). Der Code wurde vom Team geprüft und ist von allen verstanden
