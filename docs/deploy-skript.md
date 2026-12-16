### deploy.sh
#### 1. Verbindung zu AWS
- aws CLI intalliert
- aws CLI konfiguriert
### 2. Datenbank einrichten
- Mit aws CLI cloud init (cloud config) deployen 
- Warten auf DB-Start
- Prüfen, ob DB läuft und Zugangsdaten funktionieren
### 3. Webserver einrichten
- Mit aws CLI cloud init (cloud config) deployen
- Warten auf Webserver-Start
### 4. Webserver prüfen
- Warten, bis Nextcloud antwortet
### 5. URL Ausgeben
- Name und Link