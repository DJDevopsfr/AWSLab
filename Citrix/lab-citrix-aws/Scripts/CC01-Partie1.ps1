# SCRIPT CC01 - À lancer via SSM Run Command
# 1. On pointe le DNS vers DC01
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.0.10.10"

# 2. On joint le domaine lab.local
$Password = ConvertTo-SecureString "Test@2026!" -AsPlainText -Force
$Credential = New-Object System.Management.Automation.PSCredential("LAB\admin", $Password)
Add-Computer -DomainName "lab.local" -Credential $Credential -Restart -Force

#Tu attends le reboot (2 min), puis tu relances ce 2ème script, toujours via SSM