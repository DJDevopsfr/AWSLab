# SCRIPT CC01 - PARTIE 2 - Après le reboot et le join domaine
# 1. On vérifie qu'on est bien dans le domaine
Get-ComputerInfo | Select-Object CsDomain

# 2. On télécharge le Cloud Connector
# Le lien, tu le prends dans Citrix Cloud > Resource Locations > Download
# Ça ressemble à ça :
$ConnectorUrl = "https://downloads.cloud.com/XXXX/cwcconnector.exe"
Invoke-WebRequest -Uri $ConnectorUrl -OutFile "C:\cwcconnector.exe"

# 3. Installation silencieuse avec ton Customer ID
# Remplace par TON Customer ID
Start-Process -FilePath "C:\cwcconnector.exe" -ArgumentList "/quiet /CustomerId:TON-CUSTOMER-ID" -Wait

# 4. Vérification
Get-Service -Name "CitrixCloudConnectors" | Select-Object Status, Name
# Doit afficher : Running