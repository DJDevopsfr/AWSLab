# SCRIPT VDA01 - PARTIE 1 - Join domaine
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.0.10.10"

$Password = ConvertTo-SecureString "Test@2026!" -AsPlainText -Force
$Credential = New-Object System.Management.Automation.PSCredential("LAB\admin", $Password)
Add-Computer -DomainName "lab.local" -OUPath "OU=Servers,OU=Citrix,DC=lab,DC=local" -Credential $Credential -Restart -Force

#Tu attends le reboot, puis Partie 2 :