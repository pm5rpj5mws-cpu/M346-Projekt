# Nextcloud auf AWS - M346 Projekt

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
gestartet-text       Textbaustein für die Ausgabe von deploy.sh
web.yaml             Cloud-Init für den Webserver (Apache, PHP, Nextcloud)
db.yaml              Cloud-Init für den DB-Server (MariaDB)
docs/
  testprotokoll.md   Testfälle T1-T10 mit Screenshots
  problem-log.md     alle Probleme mit Ursache und Lösung
  deploy-skript.md   Ablauf von deploy.sh
  destroy-skript.md  Ablauf von destroy.sh
  commit-konvention.md
  *.png              Screenshots und Diagramme
.gitignore           verhindert, dass Schlüssel und AWS-Credentials ins Repo kommen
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
bash deploy.sh
```

3. Nach ca. 5-8 Minuten gibt das Skript die URL und die Angaben für den Installationsassistenten aus.
4. URL im Browser öffnen (`http://`, nicht `https://`) und den Assistenten mit diesen Angaben ausfüllen ([3.3](#33-installationsassistent-ausfüllen)).
5. Aufräumen: `bash destroy.sh`

## 2. Architektur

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
| Webserver | EC2 t3.small (2 GB RAM), Apache, PHP 8.3 | Nextcloud mit PHP braucht mehr Arbeitsspeicher als die DB. PHP 8.3 ist die Version aus Ubuntu 24.04 und erfüllt die Anforderung von Nextcloud 35 |
| Datenbank | EC2 t3.micro (1 GB RAM), MariaDB 10.11 | Version aus Ubuntu 24.04, erfüllt die Mindestanforderung von Nextcloud |
| Automatisierung | Bash, AWS CLI, Cloud-Init | Im Unterricht behandelt, ohne zusätzliche Software nutzbar. Cloud-Init richtet die Server beim ersten Start ohne Login ein |

### 2.1 Netzwerk und Security Groups

| Security Group | Eingehend | Quelle | Zweck |
|---|---|---|---|
| web-sg | TCP 80 | 0.0.0.0/0 | Nextcloud im Browser |
| web-sg | TCP 22 | 0.0.0.0/0 | Administration und Fehlersuche (Login nur mit dem Learner-Lab-Key `vockey`, kein Passwort) |
| db-sg | TCP 3306 | web-sg | Nur Webserver darf auf DB |
| db-sg | TCP 22 | web-sg | SSH zur DB nur über den Webserver |

### 2.2 Ablauf deploy.sh

1. Prüft, ob die AWS CLI installiert und angemeldet ist
2. Sucht die Default-VPC und das neueste Ubuntu-24.04-Image (AMI)
3. Erstellt die Security Groups `web-sg` (Port 80 und 22 von überall) und `db-sg` (Port 3306 und 22 nur von `web-sg`)
4. Startet den DB-Server (t3.micro, Key `vockey`) mit `db.yaml`, liest seine private IP aus und wartet, bis er bereit ist
5. Startet den Webserver (t3.small, Key `vockey`) mit `web.yaml` und liest seine öffentliche IP aus
6. Wartet bis zu 10 Minuten, bis Nextcloud unter `/status.php` antwortet
7. Gibt die URL und die Angaben für den Installationsassistenten aus

Details: [docs/deploy-skript.md](docs/deploy-skript.md)

### 2.3 Entscheidungen

| Entscheidung | Alternativen | Begründung |
|---|---|---|
| Apache statt Nginx | Nginx | Von Nextcloud offiziell empfohlen und dokumentiert. Die `.htaccess`-Dateien von Nextcloud (Schutz des Datenverzeichnisses, schöne URLs) wirken mit `AllowOverride All` direkt. PHP läuft über `libapache2-mod-php` ohne zusätzlichen Dienst. Nginx bräuchte PHP-FPM und eine lange eigene Konfiguration |
| MariaDB statt MySQL | MySQL, PostgreSQL | Von Nextcloud empfohlen, direkt als Ubuntu-Paket installierbar |
| DB-User `'nextcloud'@'%'` | nur IP des Webservers | `db.yaml` bleibt ohne Platzhalter und damit einfach. Der Zugriff wird über die Security Group auf den Webserver beschränkt |
| Feste Nextcloud-Version 35 | `latest` | Jedes Deploy installiert dieselbe Version, Tests bleiben wiederholbar. `latest` könnte eine neue Version mit anderen Anforderungen (z.B. neuere PHP-Version) bringen. Für die feste Version gibt es eine Prüfsummen-Datei, mit der `web.yaml` den Download kontrolliert |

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

1. Im Learner Lab unter "AWS Details" -> "AWS CLI" -> "Show" den ganzen Block kopieren und in `~/.aws/credentials` speichern. Nach jedem Neustart des Labs sind neue Credentials nötig.
2. Anmeldung prüfen: `aws sts get-caller-identity` gibt eine Account-Nummer aus.
3. Repository klonen und in den Ordner `M346-Projekt` wechseln (siehe [Schnellstart](#1-schnellstart)).
4. `bash deploy.sh` ausführen. Das Skript wartet bis zu 10 Minuten, bis Nextcloud antwortet.
5. Die Ausgabe stehen lassen: Sie enthält die URL und die Angaben für den Installationsassistenten.

![Ausgabe deploy.sh](docs/t1-deploy.png)

*Abbildung 2: Ausgabe von `deploy.sh` mit der URL und den Angaben für den Installationsassistenten (Stand Test T1). Die aktuelle Version setzt die vier Datenbank-Werte zusätzlich in Anführungszeichen.*

### 3.3 Installationsassistent ausfüllen

| Feld im Assistenten | Wert |
|---|---|
| Administrator-Konto | frei wählbar |
| Datenverzeichnis | Standard lassen (`/var/www/nextcloud/data`) |
| Datenbank | MySQL/MariaDB |
| Datenbank-Benutzer | `nextcloud` |
| Datenbank-Passwort | aus Skript-Ausgabe (steht auch in `db.yaml`) |
| Datenbank-Name | `nextcloud` |
| Datenbank-Host | aus Skript-Ausgabe (private IP `172.31.…`) |

> **Wichtig:** Die Werte **ohne die Anführungszeichen** `'...'` und ohne Leerzeichen davor oder danach eintragen. `deploy.sh` setzt die Anführungszeichen nur, damit man sieht, wo ein Wert anfängt und aufhört. Wird ein Leerzeichen oder Anführungszeichen mitkopiert, meldet der Assistent `Access denied for user`.

### 3.4 Abbau

```bash
bash destroy.sh
```

Das Skript beendet die Instanzen `web` und `db` und löscht danach `db-sg` und `web-sg`. Die Daten in Nextcloud und in der Datenbank gehen dabei verloren. Das Key Pair `vockey` gehört dem Learner Lab und bleibt bestehen. Das Skript kann mehrfach ausgeführt werden.

Details: [docs/destroy-skript.md](docs/destroy-skript.md)

## 4. Konfiguration

### 4.1 Webserver

Der Webserver wird beim ersten Start per Cloud-Init mit [`web.yaml`](web.yaml) eingerichtet. Die Datei enthält keine Passwörter und keine IPs, `deploy.sh` übergibt sie unverändert als User-Data. Die Verbindung zur Datenbank wird erst im Installationsassistenten eingetragen.

| Was | Wie | Warum |
|---|---|---|
| Apache und PHP installieren | `packages: apache2, libapache2-mod-php` | Apache führt PHP direkt aus, kein zusätzlicher Dienst nötig. Die Paketliste aktualisiert Cloud-Init vor der Installation selbst, `package_update` braucht es nicht |
| PHP-Module | `php-mysql`, `-gd`, `-curl`, `-mbstring`, `-xml`, `-zip` | Die von Nextcloud verlangten Module. `php-mysql` braucht es für die Verbindung zu MariaDB. Nur empfohlene Module (`intl`, `bcmath`, `gmp`, `imagick`) lassen wir bewusst weg: Der Server startet schneller, Nextcloud zeigt dafür in der Verwaltung Hinweise an |
| Entpacken | `bzip2` | Wird von `tar -xj` für das `.tar.bz2`-Archiv gebraucht |
| Fehler sichtbar machen | `set -ex` als erster `runcmd`-Befehl | Jeder Befehl erscheint im Log `/var/log/cloud-init-output.log`, beim ersten Fehler bricht das Skript ab |
| Nextcloud herunterladen | `latest-35.tar.bz2` von `download.nextcloud.com` | Feste Version, Archiv-Variante wie im Auftrag verlangt (kein Docker, kein Web Installer) |
| Download prüfen (beide Dateien mit einem `wget`) | `sha256sum -c --ignore-missing latest-35.tar.bz2.sha256` | Ein beschädigter oder manipulierter Download wird nicht installiert. `--ignore-missing`, weil die Datei auch eine Prüfsumme für `latest-35.metadata` enthält, die wir nicht laden |
| Entpacken und Rechte | `tar -xjf ... -C /var/www/`, `chown -R www-data:www-data` | Apache läuft als `www-data` und muss in den Ordner schreiben können (Konfiguration, Daten) |
| VirtualHost | `nextcloud.conf` mit `DocumentRoot /var/www/nextcloud`, `AllowOverride All` | Der Assistent erscheint direkt unter `http://<IP>/`. `AllowOverride All` aktiviert die `.htaccess`-Regeln von Nextcloud. `FollowSymLinks` setzt Apache für `/var/www` schon standardmässig |
| Seite aktivieren | `a2ensite nextcloud`, `a2dissite 000-default` | Die Ubuntu-Standardseite würde sonst unter `/` erscheinen |
| Apache-Module | `a2enmod rewrite headers` | Von Nextcloud verlangt. `env`, `dir` und `mime` sind bei Ubuntu schon aktiv |
| Apache neu starten | `systemctl restart apache2` | Lädt Seite und Module. Bei einem Fehler in der Konfiguration bricht `set -ex` das Skript ab |

### 4.2 Datenbank

Der DB-Server wird beim ersten Start per Cloud-Init mit [`db.yaml`](db.yaml) eingerichtet. Die Datei enthält keine Platzhalter, `deploy.sh` übergibt sie unverändert als User-Data.

| Was | Wie | Warum |
|---|---|---|
| MariaDB installieren | `packages: mariadb-server` | Kompatible Datenbank für Nextcloud |
| Nur interne IP | Private IP (`hostname -I`) als `bind-address` in `99-ip.cnf` schreiben | MariaDB lauscht nur im internen Netz. `99-` wird zuletzt gelesen und überschreibt den Standard `127.0.0.1` |
| Datenbank | `CREATE DATABASE nextcloud` | Hier speichert Nextcloud seine Daten |
| DB-User | `'nextcloud'@'%'` mit `GRANT ALL` auf `nextcloud.*` | Eigener User statt root, nur Rechte auf die eigene Datenbank |
| Root-Passwort | `ALTER USER root ...` als letzter Befehl | Danach braucht jeder `mysql`-Befehl als root ein Passwort |

### 4.3 Sicherheit

| Massnahme | Umsetzung | Bewusste Vereinfachung |
|---|---|---|
| DB nur intern erreichbar | `bind-address` auf private IP, Port 3306 nur von `web-sg` | DB-User `'nextcloud'@'%'` statt nur Web-IP, abgesichert durch die Security Group |
| Root-Passwort | Langes Passwort per `ALTER USER` | - |
| Keine Secrets im Repo | `.gitignore` für `*.pem` | DB-Passwörter stehen in `db.yaml`. Im echten Betrieb würden wir sie zufällig erzeugen (`openssl rand`) |

## 5. Tests

Alle zehn Testfälle wurden am 16.12.2026 durchgeführt und bestanden. Vorgehen, Screenshots und Massnahmen stehen im [Testprotokoll](docs/testprotokoll.md).

| Test | Testfall | Testperson | Ergebnis | Fazit |
|---|---|---|---|---|
| [T1](docs/testprotokoll.md#t1---deploy-skript-läuft-ohne-fehler) | `deploy.sh` läuft ohne Fehler | Lars Knöpfel | bestanden | Server und Security Groups werden automatisch erstellt |
| [T2](docs/testprotokoll.md#t2---assistent-unter-httpip) | Assistent unter `http://<IP>/` | Lars Knöpfel | bestanden | Assistent erscheint direkt unter der IP |
| [T3](docs/testprotokoll.md#t3---installation-mit-ausgegebenen-daten) | Installation mit ausgegebenen Daten | Lars Knöpfel | bestanden | Die Angaben aus `deploy.sh` stimmen |
| [T4](docs/testprotokoll.md#t4---port-3306-von-aussen-nicht-erreichbar) | Port 3306 von aussen nicht erreichbar | Iago Garcia Bärtsch | bestanden | DB ist aus dem Internet gesperrt |
| [T5](docs/testprotokoll.md#t5---verbindung-web---db-über-private-ip) | Verbindung Web -> DB über private IP | Iago Garcia Bärtsch | bestanden | Webserver erreicht die DB intern |
| [T6](docs/testprotokoll.md#t6---mariadb-lauscht-nur-auf-privater-ip) | MariaDB lauscht nur auf privater IP | Iago Garcia Bärtsch | bestanden | `bind-address` wirkt |
| [T7](docs/testprotokoll.md#t7---root-login-ohne-sudo-nur-mit-richtigem-passwort) | Root-Login nur mit richtigem Passwort | Iago Garcia Bärtsch | bestanden | Falsches Passwort wird abgelehnt |
| [T8](docs/testprotokoll.md#t8---datei-hoch--und-herunterladen) | Datei hoch- und herunterladen | Lars Knöpfel | bestanden | Nextcloud ist benutzbar |
| [T9](docs/testprotokoll.md#t9---destroysh-und-erneutes-deploysh) | `destroy.sh` und erneutes `deploy.sh` | Lars Knöpfel | bestanden | Abbau und Neuaufbau funktionieren |
| [T10](docs/testprotokoll.md#t10---ssh-zur-db-von-aussen-gesperrt) | SSH zur DB von aussen gesperrt | Iago Garcia Bärtsch | bestanden | SSH geht nur über den Webserver |

## 6. Probleme und Lösungen

Alle Probleme mit Ursache und Lösung: [docs/problem-log.md](docs/problem-log.md)

## 7. Projektorganisation

### 7.1 Aufgabenverteilung

| Person | Aufgaben | Zeitaufwand |
|---|---|---|
| Iago Garcia Bärtsch | `db.yaml`, Ordnerstruktur und Doku-Vorlagen, Organisation und Abgabe, Reviews der Pull Requests, Problem-Log (P-01 bis P-08, P-13), Tests T4 bis T7 und T10, Doku Architektur, Datenbank und Sicherheit | 6.5 h (Stand 16.12.) |
| Lars Knöpfel | GitHub-Repository, `web.yaml`, Doku Webserver und Entscheidungen, Tests T1 bis T3, T8 und T9 mit Screenshots, Reviews PR #2 und #4, Problem-Log (P-09 bis P-12) | 7.75 h (Stand 16.12.) |
| Leandra Gut | `deploy.sh`, `destroy.sh`, Doku `docs/deploy-skript.md` und `docs/destroy-skript.md` | 6.5 h (Stand 16.12.) |

Ursprünglich waren die Tests T1 bis T10 und das Problem-Log bei Leandra eingeplant. Weil Leandra einige Tage krank war und `destroy.sh` erst am letzten Tag fertig wurde (siehe [Reflexion](#leandra-gut)), haben Iago und Lars die Tests übernommen. Jede Person hat das Problem-Log für ihre eigenen Probleme geführt.

### 7.2 Zeitjournal

| Datum | Dauer | Wer | Tätigkeit |
|---|---|---|---|
| 25.11.2026 | 15 min | Lars Knöpfel | GitHub-Repository erstellt, Team eingeladen |
| 02.12.2026 | 30 min | Iago Garcia Bärtsch | Werkzeuge geprüft (Git Bash, AWS CLI, SSH, OpenSSL, curl) |
| 09.12.2026 | 90 min | alle | Projektauftrag und Bewertungskriterien gelesen, in AWS und Nextcloud eingelesen |
| 09.12.2026 | 30 min | alle | Aufgaben als To-dos erfasst und verteilt |
| 09.12.2026 | 30 min | Iago Garcia Bärtsch | Ordnerstruktur, `.gitignore`, `.gitattributes`, README- und Doku-Vorlagen (PR #2) |
| 09.12.2026 | 30 min | Iago Garcia Bärtsch | `db.yaml` geschrieben und vereinfacht, README Datenbank und Sicherheit (PR #4) |
| 09.12.2026 | 45 min | Lars Knöpfel | `web.yaml` geschrieben (PR #1) |
| 09.12.2026 | 15 min | Lars Knöpfel | PR #2 (Ordnerstruktur) reviewt |
| 09.12.2026 | 20 min | Lars Knöpfel | Review-Punkte PR #1 umgesetzt: Passwort und `DB_IP` entfernt, `set -ex`, feste Version 35 (P-09) |
| 09.12.2026 | 15 min | Lars Knöpfel | Review-Punkte umgesetzt: Prüfsumme, `apache2ctl configtest` (P-10) |
| 09.12.2026 | 15 min | Lars Knöpfel | `main` lokal in den Branch geholt, weil "Update branch" fehlt (P-11) |
| 09.12.2026 | 60 min | Leandra Gut | Einarbeitung AWS CLI, Ablauf `deploy.sh` geplant |
| 10.12.2026 | 30 min | Leandra Gut | Dokumentation `docs/deploy-skript.md` |
| 10.12.2026 | 90 min | Leandra Gut | `deploy.sh` geschrieben: Security Groups, Instanzen, Warteschleife (PR #3) |
| 11.12.2026 | 45 min | Iago Garcia Bärtsch | PR #1 und PR #3 reviewt, Funde ins Problem-Log (P-04 bis P-08) |
| 14.12.2026 | 60 min | Iago Garcia Bärtsch | Review PR #3, PR #1 freigegeben, README ergänzt, Reflexion |
| 15.12.2026 | 25 min | Lars Knöpfel | PR #4 (`db.yaml`) reviewt |
| 16.12.2026 | 45 min | Lars Knöpfel | README 4.1 Webserver, Begründungen in 2.3, Reflexion (PR #5) |
| 16.12.2026 | 20 min | Lars Knöpfel | Branch neu vom aktuellen `main` erstellt (P-12) |
| 16.12.2026 | 20 min | Lars Knöpfel | `web.yaml` nach Review gekürzt, README 4.1 angepasst |
| 16.12.2026 | 20 min | Lars Knöpfel | Reflexion vereinfacht, Problem-Log P-09 bis P-12 |
| 16.12.2026 | 20 min | Lars Knöpfel | Gekürzte `web.yaml` im Learner Lab getestet, Assistent erscheint |
| 16.12.2026 | 90 min | Leandra Gut | Review-Punkte in `deploy.sh` umsetzen, `destroy.sh` |
| 16.12.2026 | 30 min | Iago Garcia Bärtsch, Lars Knöpfel | Gesamttest T1-T10 im Learner Lab, Testprotokoll |
| 16.12.2026 | 45 min | Iago Garcia Bärtsch | Doku zu den Tests, README und Skripte aufgeräumt (PR #11, #14), PR #12 und #13 reviewt |
| 16.12.2026 | 45 min | Lars Knöpfel | Aufgabenverteilung und Hinweis zum Assistenten im README (PR #12, #13), PR #11 und #14 reviewt |

### 7.3 Git-Workflow

- Branch-Regel: kein direkter Push auf `main`, Merge nur über Pull Request mit 1 Review
- Branch-Namen: `feature/...`, `fix/...`, `docs/...`, `test/...`

### 7.4 Commit-Konvention

`<typ>(<bereich>): <beschreibung>` nach [Conventional Commits](https://www.conventionalcommits.org/de/), z.B. `feat(db): mariadb per cloud-init einrichten`. Regeln und Beispiele: [docs/commit-konvention.md](docs/commit-konvention.md)

## 8. Reflexion

### Zielerreichung

| Ziel aus dem Auftrag | Erreicht | Bemerkung |
|---|---|---|
| Service in der Cloud funktionstüchtig | ja | Nextcloud lässt sich installieren und benutzen (T1, T3, T8) |
| Infrastructure as Code, einfache Inbetriebnahme | ja | Ein Befehl (`bash deploy.sh`), auch nach dem Abbau wiederholbar (T1, T9) |
| Doku in Markdown im Repo | ja | README und `docs/` mit Tabellen, Diagramm und Links |
| Testfälle mit Screenshots | ja | T1 bis T10 bestanden, siehe [Testprotokoll](docs/testprotokoll.md) |

### Was gut lief

- Klare Aufteilung: Jede Person war für eine Datei verantwortlich (`db.yaml`, `web.yaml`, `deploy.sh`) und hat in einem eigenen Branch gearbeitet.
- Die Reviews in den Pull Requests haben Fehler gefunden, bevor sie in `main` kamen, z.B. einen vergessenen Platzhalter und einen festen Link in `deploy.sh` (P-04, P-06).
- Wir haben die Dateien bewusst einfach gehalten, z.B. `db.yaml` ohne Platzhalter. So können alle drei jede Datei erklären.

### Was wir anders machen würden

- Früher mit `deploy.sh` beginnen und früher gemeinsam testen. Erst mit dem Skript konnten wir alles zusammen ausprobieren.
- Git-Grundlagen vorher üben. Mehrere Probleme kamen von Git und nicht vom Code (P-01 bis P-03).

### Persönliche Reflexion

#### Iago Garcia Bärtsch
Ich war für `db.yaml`, einen Teil der Organisation und die Abgabe zuständig. Am meisten gelernt habe ich bei der Datenbank: Warum MariaDB mit `bind-address` nur auf der privaten IP lauschen muss und warum das Root-Passwort als letzter Befehl kommt. Meine erste Version war mit KI erstellt und zu kompliziert, darum habe ich sie stark vereinfacht und die Nachteile im README unter "Sicherheit" festgehalten. Schwierig war für mich, mir alle Git-Befehle richtig zu merken und abzutippen. Ich habe Dateien verschoben statt kopiert und eine Datei im falschen Commit gehabt (P-01 bis P-03). Beim nächsten Projekt würde ich früher einen Gesamttest planen, statt jede Datei einzeln fertig zu machen.

#### Lars Knöpfel
Ich habe die `web.yaml` geschrieben und den Webserver dokumentiert. Meine erste Version hat zwar funktioniert, aber im Review hat Iago einige Fehler gefunden, zum Beispiel ein Passwort, das direkt in der Datei stand. Dabei habe ich gelernt, dass man so etwas nicht einfach wieder löschen kann, weil es in Git trotzdem gespeichert bleibt. Am Anfang fand ich die vielen Review-Kommentare etwas mühsam, aber am Ende war die Datei viel besser und auch kürzer. Bei Git hatte ich am meisten Mühe, zum Beispiel als der Knopf "Update branch" gefehlt hat (P-11) und als mein Branch nicht auf dem neusten Stand war (P-12). Bei Erklärungen und Git-Befehlen hat mir ein KI-Tool geholfen. Allgemein habe ich gemerkt, dass es in einem Gruppenprojekt wichtig ist, dass jemand anderes den eigenen Teil anschaut, und dass man gut absprechen muss, wer was macht. Beim nächsten Projekt würde ich früher anfangen und meinen Teil früher zusammen mit den anderen testen, nicht erst am Schluss.

#### Leandra Gut
Ich habe die Deploy- und Destroy-Skripte geschrieben und Anleitungen dafür verfasst. Als ich mein erstes Deploy-Skript geschrieben habe, war das Datenbank-YAML noch nicht fertig. Deswegen habe ich dafür einen Placeholder verwendet. Im Review hat Iago gewünscht, das Skript zu vereinfachen und alle Skripte aus dem «Skripte»-Ordner in den Root zu verschieben. Danach habe ich das Destroy-Skript mit Unterstützung durch KI geschrieben. Ich habe bei diesem Prozess viel gelernt. Das Deploy-Skript ist um die 100 Zeilen lang, und allein das war eine Herausforderung. Das Recherchieren nach bestimmten Commands und Features hat am meisten Zeit in Anspruch genommen. Ich habe das Ganze mit meinem Partner, der als Softwaredeveloper arbeitet, nochmals durchgeschaut und überprüft, wobei ich auch von ihm viel lernen konnte. Ich kenne mich jetzt auch mit Git und GitHub besser aus. Ich konnte das Destroy-Skript erst am letzten Tag hochladen, da ich die Tage davor krank war. Dadurch ging leider Zeit verloren und es entstand mehr Stress. Beim nächsten Projekt würde ich früher anfangen, sodass am Schluss kein Zeitdruck entsteht.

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
