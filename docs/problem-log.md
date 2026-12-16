# Problem-Log

[Zurück zum README](../README.md)

Jedes Problem sofort eintragen. Im Commit, der es behebt, die ID angeben.

| ID | Datum | Person | Problem | Ursache | Lösung | Status |
|---|---|---|---|---|---|---|
| P-01 | 02.12. | Iago | `cp`: "No such file or directory" | Vorlage wurde verschoben statt kopiert | Dateien im Repo-Ordner verwenden | gelöst |
| P-02 | 02.12. | Iago | `git status` zeigt `AD deploy.sh` | Datei nach `git add` gelöscht | Skripte aus dem Commit weggelassen | gelöst |
| P-03 | 09.12. | Iago | README im Commit von `db.yaml`, danach "nothing to commit" | README war schon vorgemerkt | Message mit `git commit --amend` angepasst | gelöst |
| P-04 | 11.12. | Review | Platzhalter `<<TODO: DB-file>>` in `deploy.sh` | `db.yaml` gab es noch nicht | `file://db.yaml` | gelöst |
| P-05 | 11.12. | Review | `deploy.sh` findet die YAML-Dateien nicht | Skript in `skripts/`, YAML im Root | `deploy.sh` ins Root | gelöst |
| P-06 | 11.12. | Review | Fester Link `http://10.10.10.10.10` | Testwert nicht ersetzt | `http://$WEB_IP` | gelöst |
| P-07 | 11.12. | Review | DB-Angaben fehlen in der Ausgabe | Anforderung im Auftrag übersehen | Host, Name, User, Passwort ausgeben | gelöst |
| P-08 | 11.12. | Review | Zweiter Start scheitert (Security Group existiert) | `destroy.sh` fehlt | `destroy.sh` erstellen | gelöst |
| P-09 | 09.12. | Lars | DB-Passwort im Klartext in `web.yaml` (Review PR #1) | Ich wollte die DB-Angaben für den Installationsassistenten in der Konsole ausgeben. `db.yaml` gab es noch nicht, darum habe ich das Passwort direkt in `web.yaml` geschrieben | Zeile entfernt, Passwort wird nicht mehr verwendet (bleibt in der Git-History) | gelöst |
| P-10 | 09.12. | Lars | `sha256sum -c` meldet eine fehlende Datei | `.sha256`-Datei enthält auch eine Prüfsumme für `latest-35.metadata` | `sha256sum -c --ignore-missing` | gelöst |
| P-11 | 09.12. | Lars | Knopf "Update branch" fehlt in der PR | Repo-Einstellung "Always suggest updating pull request branches" ist aus | `main` lokal mit `git pull origin main` in den Branch geholt | gelöst |
| P-12 | 16.12. | Lars | Branch `docs/webserver` ohne `docs/` und `db.yaml`, PR hätte Konflikt im README | Branch vom alten `feature/web-yaml` erstellt, lokales `main` nicht aktualisiert | Neuer Branch vom aktuellen `main`, Dateien mit `git checkout docs/webserver -- <datei>` übernommen | gelöst |
| P-13 | 16.12. | Lars | Nextcloud-Assistent meldet `Access denied for user` | Beim Kopieren aus der Ausgabe von `deploy.sh` kam ein Leerzeichen vor `nextcloud` mit | Werte ohne Leerzeichen eingetippt. `deploy.sh` gibt die DB-Angaben jetzt in Anführungszeichen aus, Hinweis im README (3.3) | gelöst |
