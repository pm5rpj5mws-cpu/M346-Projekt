### deploy.sh
#### 1. Verbindung zu AWS
- TBD: EC2 instanz selber einrichten oder macht das der Skript?
- SSH Key
### 2. SSH Verbindung testen
- Falls Verbindung nicht klappt:
	- Fehler: Keine VM
	- Fehler: Invalid Key/Kein Zugriff
- Falls Verbindung klappt:
### 3. Environment & Packages Prüfen
- Prüfen, ob die Umgebung dem Cloud-init entspricht
- Ubuntu 24.04
- Erforderliche Packages:
	- apache2
	- https://docs.nextcloud.com/server/stable/admin_manual/installation/example_ubuntu.html
### 5. Datenbankverbindung testen
- Prüfen, ob Zugangsdaten funktionieren
### 6. Nextcloud installieren
- Download https://download.nextcloud.com/server/releases/latest.zip
- Extrahieren
- Installieren
### 7. Nextcloud starten/service einrichten
- Starten
### 8. URL Ausgeben
- Name und Link