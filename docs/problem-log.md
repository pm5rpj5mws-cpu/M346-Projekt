# Problem-Log

[Zurück zum README](../README.md)

Jedes Problem sofort eintragen. Im Commit, der es behebt, die ID angeben.

| ID | Datum | Person | Problem | Ursache | Lösung | Status |
|---|---|---|---|---|---|---|
| P-01 | 02.12. | Iago | `cp`: "No such file or directory" | Vorlage wurde verschoben statt kopiert | Dateien im Repo-Ordner verwenden | gelöst |
| P-02 | 02.12. | Iago | `git status` zeigt `AD deploy.sh` | Datei nach `git add` gelöscht | Skripte aus dem Commit weggelassen | gelöst |
| P-03 | 09.12. | Iago | README im Commit von `db.yaml`, danach "nothing to commit" | README war schon vorgemerkt | Message mit `git commit --amend` angepasst | gelöst |
| P-04 | 11.12. | Review | Platzhalter `<<TODO: DB-file>>` in `deploy.sh` | `db.yaml` gab es noch nicht | `file://db.yaml` | offen |
| P-05 | 11.12. | Review | `deploy.sh` findet die YAML-Dateien nicht | Skript in `skripts/`, YAML im Root | `deploy.sh` ins Root | offen |
| P-06 | 11.12. | Review | Fester Link `http://10.10.10.10.10` | Testwert nicht ersetzt | `http://$WEB_IP` | offen |
| P-07 | 11.12. | Review | DB-Angaben fehlen in der Ausgabe | Anforderung im Auftrag übersehen | Host, Name, User, Passwort ausgeben | offen |
| P-08 | 11.12. | Review | Zweiter Start scheitert (Security Group existiert) | `destroy.sh` fehlt | `destroy.sh` erstellen | offen |
