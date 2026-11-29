# SCRIPT VDA01 - PARTIE 2 - Installation VDA
# 1. On télécharge le VDA depuis Citrix Cloud
# Dans Citrix Cloud > DaaS > Downloads > Télécharge "Virtual Delivery Agent for Windows Server OS"
# Tu mets le fichier sur un S3 ou tu le télécharges direct
# Exemple si tu l'as mis sur ton S3 :
# Read-S3Object -BucketName "ton-bucket-lab" -Key "VDAServerSetup_2402.exe" -File "C:\VDAServerSetup.exe"

# Si tu l'as déjà copié manuellement sur C:\
# 2. Installation silencieuse
# /controllers = tes Cloud Connectors, c'est eux qui font le pont
# /enable_hdx_ports = ouvre 1494 et 2598
# /optimize = optimise pour Citrix

Start-Process -FilePath "C:\VDAServerSetup.exe" -ArgumentList `
  "/components VDA /controllers `"10.0.10.11`" /enable_hdx_ports /enable_remote_assistance /optimize /quiet /noreboot" -Wait

# 3. Vérification
Get-Service -Name "BrokerAgent" | Select-Object Status, Name
# Doit afficher : Running

# 4. On reboot à la main à la fin
Restart-Computer -Force