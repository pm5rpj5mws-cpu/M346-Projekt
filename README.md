# Nextcloud auf AWS - M346 Projekt

<!-- Hinweis fürs Team: Kommentare wie dieser werden auf GitHub nicht angezeigt. Ersetzt alle TODO und löscht die Kommentare vor der Abgabe. -->

| | |
|---|---|
| Modul | M346 Cloudlösungen konzipieren und realisieren |
| Schule | GBS St.Gallen |
| Team | TODO Name A, TODO Name B, TODO Name C |
| Lehrperson | TODO |
| Abgabe | TODO Datum |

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
git clone TODO-REPO-URL
cd TODO-REPO-NAME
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

*Abbildung 1: TODO Erklärung in 1-2 Sätzen.*

| Komponente | Wahl | Begründung |
|---|---|---|
| Region | us-east-1 | TODO |
| Betriebssystem | Ubuntu 24.04 LTS | TODO |
| Webserver | EC2 TODO-Typ, Apache, PHP TODO-Version | TODO |
| Datenbank | EC2 TODO-Typ, MariaDB TODO-Version | TODO |
| Automatisierung | Bash, AWS CLI, Cloud-Init | TODO |

### 2.1 Netzwerk und Security Groups

| Security Group | Eingehend | Quelle | Zweck |
|---|---|---|---|
| sg-web | TCP 80 | 0.0.0.0/0 | Nextcloud im Browser |
| sg-web | TCP 22 | 0.0.0.0/0 | Administration (nur mit Key, TODO Begründung) |
| sg-db | TCP 3306 | sg-web | Nur Webserver darf auf DB |
| sg-db | TCP 22 | sg-web | SSH zur DB nur über den Webserver |

### 2.2 Ablauf deploy.sh

TODO nummerierte Liste der 8 Schritte

### 2.3 Entscheidungen

| Entscheidung | Alternativen | Begründung |
|---|---|---|
| Apache statt Nginx | Nginx | TODO |
| MariaDB statt MySQL | MySQL, PostgreSQL | TODO |
| Datenverzeichnis ausserhalb Webroot | /var/www/nextcloud/data | TODO |
| DB-User auf IP des Webservers | Subnetz `172.31.%` | TODO |
| Feste Nextcloud-Version 35 | `latest` | TODO |
| Feste Zone us-east-1a | beliebige Zone | TODO |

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
| Datenverzeichnis | aus Skript-Ausgabe |
| Datenbank | MySQL/MariaDB |
| Datenbank-Benutzer | aus Skript-Ausgabe |
| Datenbank-Passwort | aus Skript-Ausgabe |
| Datenbank-Name | aus Skript-Ausgabe |
| Datenbank-Host | aus Skript-Ausgabe (private IP) |

### 3.4 Abbau

TODO `./destroy.sh` beschreiben.

## 4. Konfiguration

### 4.1 Webserver

<!-- Was macht web.yaml und warum? Tabelle Was / Wie / Warum. -->

TODO

### 4.2 Datenbank

<!-- bind-address, Security Group, Root-Passwort, DB-User auf Web-IP beschränkt -->

TODO

### 4.3 Sicherheit

| Massnahme | Umsetzung |
|---|---|
| DB nur intern erreichbar | TODO |
| Root-Passwort | TODO |
| Keine Secrets im Repo | TODO |

## 5. Tests

Übersicht, Details und Screenshots in [docs/testprotokoll.md](docs/testprotokoll.md).

| ID | Testfall | Ergebnis |
|---|---|---|
| T1 | Deploy-Skript läuft durch | TODO |
| T2 | Assistent unter `/` | TODO |
| T3 | Installation mit ausgegebenen Daten | TODO |
| T4 | DB von aussen nicht erreichbar | TODO |
| T5 | Verbindung Web -> DB | TODO |
| T6 | MariaDB lauscht nur auf privater IP | TODO |
| T7 | Root nur mit Passwort | TODO |
| T8 | Datei hoch- und herunterladen | TODO |
| T9 | destroy.sh und erneutes deploy.sh | TODO |
| T10 | SSH zur DB von aussen gesperrt | TODO |

## 6. Probleme und Lösungen

Alle Probleme mit Ursache, Lösung und Begründung: [docs/problem-log.md](docs/problem-log.md)

## 7. Projektorganisation

### 7.1 Aufgabenverteilung

| Person | Aufgaben | Zeitaufwand |
|---|---|---|
| TODO A | db.yaml, Organisation, Abgabe, Doku Architektur und Datenbank | TODO h |
| TODO B | web.yaml, Test durch Lehrperson vorbereiten, Doku Webserver | TODO h |
| TODO C | deploy.sh, destroy.sh, Tests T1-T10, Problem-Log | TODO h |

### 7.2 Git-Workflow

- Branch-Regel: kein direkter Push auf `main`, Merge nur über Pull Request mit 1 Review
- Branch-Namen: `feature/...`, `fix/...`, `docs/...`, `test/...`

### 7.3 Commit-Konvention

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

#### TODO Name A
TODO

#### TODO Name B
TODO

#### TODO Name C
TODO

### Mögliche Erweiterungen

- HTTPS mit eigener Domain und Let's Encrypt
- Elastic IP, damit die Adresse nach einem Neustart gleich bleibt
- TODO

## 9. Quellen

- [Nextcloud Admin Manual - Installation on Linux](https://docs.nextcloud.com/server/latest/admin_manual/installation/source_installation.html)
- [Nextcloud Systemanforderungen](https://docs.nextcloud.com/server/latest/admin_manual/installation/system_requirements.html)
- [Cloud-Init Dokumentation](https://cloudinit.readthedocs.io/)
- [AWS CLI Referenz EC2](https://docs.aws.amazon.com/cli/latest/reference/ec2/)
- TODO verwendete Hilfsmittel (z.B. KI-Tools, falls erlaubt)
