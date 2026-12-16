# Testprotokoll

[Zurück zum README](../README.md)

## Testumgebung

| | |
|---|---|
| Cloud | AWS Academy Learner Lab, us-east-1 |
| Getesteter Stand | Commit TODO |
| Browser | TODO |

## Übersicht

| ID | Testfall | Datum | Testperson | Ergebnis |
|---|---|---|---|---|
| T1 | `./deploy.sh` läuft ohne Fehler | TODO | TODO | TODO |
| T2 | Assistent unter `http://<IP>/` | 16.12.2026 | Lars Knöpfel | ✅ bestanden |
| T3 | Installation mit ausgegebenen Daten | TODO | TODO | TODO |
| T4 | Port 3306 von aussen nicht erreichbar | TODO | TODO | TODO |
| T5 | Verbindung Web -> DB über private IP | TODO | TODO | TODO |
| T6 | MariaDB lauscht nur auf privater IP | TODO | TODO | TODO |
| T7 | Root-Login (ohne sudo) nur mit richtigem Passwort | TODO | TODO | TODO |
| T8 | Datei hoch- und herunterladen | TODO | TODO | TODO |
| T9 | destroy.sh und erneutes deploy.sh | TODO | TODO | TODO |
| T10 | SSH zur DB von aussen gesperrt | TODO | TODO | TODO |

---

## T1 - Deploy-Skript läuft ohne Fehler

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | TODO JJJJ-MM-TT, HH:MM |
| Testperson | TODO |
| Vorgehen | TODO |
| Erwartet | Skript endet ohne Fehler, gibt URL und DB-Angaben aus |
| Ergebnis | TODO ✅ bestanden / ❌ nicht bestanden |

![T1](t1-deploy.png)

*Abbildung T1: TODO*

**Fazit:** TODO
**Massnahmen / Empfehlungen:** TODO

---

## T2 - Assistent unter `http://<IP>/`

| Feld | Inhalt |
|---|---|
| Testzeitpunkt | 2026-12-16, 15:19 |
| Testperson | Lars Knöpfel |
| Vorgehen | EC2-Instanz (Ubuntu 24.04, t3.small, Key `vockey`, Port 80 und 22 offen) von Hand gestartet, gekürzte `web.yaml` (Commit `073b810`) als User Data eingefügt, nach ca. 5 Minuten `http://<Public-IP>/` im Browser geöffnet |
| Erwartet | Der Nextcloud-Installationsassistent erscheint direkt unter `/`, nicht die Apache-Standardseite |
| Ergebnis | ✅ bestanden |

![T2](t2-assistent.png)

*Abbildung T2: Der Nextcloud-Assistent erscheint direkt unter der IP. Als Datenbank wird MySQL/MariaDB angeboten.*

**Fazit:** `web.yaml` installiert Apache, PHP und Nextcloud 35 ohne Fehler, der VirtualHost zeigt direkt auf Nextcloud.
**Massnahmen / Empfehlungen:** Test mit `deploy.sh` wiederholen, sobald PR #3 gemergt ist (zusammen mit T1). Der Hinweis "Nur MySQL/MariaDB ist verfügbar" ist gewollt, da wir nur `php-mysql` installieren.

---

<!-- Block oben für T3 bis T10 kopieren. Screenshots direkt in docs/ ablegen, z.B. docs/t2-assistent.png -->
