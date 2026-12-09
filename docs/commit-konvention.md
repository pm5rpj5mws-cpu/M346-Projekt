# Commit-Konvention

[Zurück zum README](../README.md)

Alle Commits in diesem Repository folgen demselben Schema. So ist in der History auf einen Blick sichtbar, **wer** **wann** **was** geändert hat. Das Schema orientiert sich an [Conventional Commits](https://www.conventionalcommits.org/de/).

## Format

```text
<typ>(<bereich>): <beschreibung>
```

Beispiel: `feat(db): bind-address auf private ip setzen`

| Teil | Regel |
|---|---|
| `typ` | genau einer aus der Tabelle [Typen](#typen), klein geschrieben |
| `bereich` | genau einer aus der Tabelle [Bereiche](#bereiche), in Klammern |
| `:` + Leerzeichen | trennt Kopf und Beschreibung |
| `beschreibung` | Deutsch, Präsens ("setzen", nicht "gesetzt"), beginnt klein, kein Punkt am Ende, max. ca. 60 Zeichen, sagt **was** sich ändert |

## Typen

| Typ | Wann verwenden | Beispiel |
|---|---|---|
| `feat` | neue Funktion oder neuer Installationsschritt | `feat(web): nextcloud-archiv mit prüfsumme herunterladen` |
| `fix` | Fehler behoben, mit Problem-ID aus dem [Problem-Log](problem-log.md) | `fix(deploy): feste availability zone us-east-1a setzen (P-32)` |
| `docs` | nur Dokumentation geändert | `docs(readme): architekturdiagramm ergänzen` |
| `test` | Testfall oder Testprotokoll | `test(test): testfall T4 mit screenshot dokumentieren` |
| `refactor` | Code umgebaut, Verhalten bleibt gleich | `refactor(deploy): launch-funktion für beide instanzen` |
| `chore` | Sonstiges: `.gitignore`, Ordner, Dateinamen | `chore(git): gitignore für pem-dateien anlegen` |

## Bereiche

| Bereich | Betrifft |
|---|---|
| `web` | `web.yaml` (Apache, PHP, Nextcloud) |
| `db` | `db.yaml` (MariaDB) |
| `deploy` | `deploy.sh` und `destroy.sh` |
| `readme` | `README.md` (inkl. Architektur und Reflexion) |
| `test` | `docs/testprotokoll.md` und Screenshots |
| `log` | `docs/problem-log.md` |
| `git` | `.gitignore`, `.gitattributes`, Repo-Einstellungen |

## Regeln

1. **Ein Commit = eine Änderung**, die sich in einem Satz beschreiben lässt. Lieber drei kleine Commits als einen grossen.
2. **Nur Getestetes committen.** Ein kaputter Stand auf `main` blockiert alle.
3. **Problem-ID angeben**, wenn ein Commit ein Problem aus dem Problem-Log löst: `(P-12)` am Ende.
4. **Eigener Account:** Jede Person committet mit ihrem eigenen GitHub-Account (`git config user.name` und `user.email` prüfen).
5. **Keine Geheimnisse:** Nie Passwörter, `.pem`-Dateien oder `zugangsdaten.txt` committen.

## Nicht erlaubt

| Schlecht | Warum | Besser |
|---|---|---|
| `update` | sagt nicht, was | `docs(readme): inbetriebnahme beschreiben` |
| `fix` | welcher Fehler? | `fix(db): nextcloud-user auf web-ip beschränken (P-11)` |
| `Final version!!` | kein Typ, kein Bereich | `chore(git): abgabestand markieren` |
| `Added DB stuff.` | Englisch, Vergangenheit, Punkt | `feat(db): mariadb per cloud-init installieren` |
| `WIP`, `asdf`, `test123` | nicht aussagekräftig | Änderung erst committen, wenn sie fertig ist |

## Branches und Pull Requests

| Was | Schema | Beispiel |
|---|---|---|
| Branch | `<typ>/<kurzer-name>` mit Bindestrichen | `feature/db-cloud-init`, `fix/crlf-line-endings`, `docs/testprotokoll` |
| PR-Titel | gleiches Format wie ein Commit | `feat(db): mariadb mit privater ip einrichten` |
| Merge | nur über Pull Request mit Review einer anderen Person | - |
| Merge-Konflikt | automatisch erzeugte Message `Merge branch ...` stehen lassen | - |

Branch-Präfixe: `feature/` (neue Funktion), `fix/` (Fehler), `docs/` (Dokumentation), `test/` (Tests), `chore/` (Sonstiges).

## Spickzettel

```bash
git switch main && git pull
git switch -c feature/db-cloud-init
git add db.yaml
git commit -m "feat(db): bind-address auf private ip setzen"
git push -u origin feature/db-cloud-init
# auf GitHub: Pull Request öffnen -> eine andere Person reviewt -> Merge
```
