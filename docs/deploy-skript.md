### deploy.sh
#### 1. Verbindung zu AWS
- TBD: EC2 instanz selber einrichten oder macht das der Skript?
- SSH Key
### 2. SSH Verbindung testen
- Falls Verbindung nicht klappt:
	- Fehler: Keine VM
	- Fehler: Invalid Key/Kein Zugriff
- Falls Verbindung klappt:
### 3. Datenbankverbindung testen
- Prüfen, ob Zugangsdaten funktionieren
### 4. Environment & Packages Prüfen
- Prüfen, ob die Umgebung dem Cloud-init entspricht
- Ubuntu 24.04
- Erforderliche Packages:
	- apache2
	- https://docs.nextcloud.com/server/stable/admin_manual/installation/example_ubuntu.html
- Prüfen, ob Nextcloud erreichbar ist
### 5. URL Ausgeben
- Name und Link