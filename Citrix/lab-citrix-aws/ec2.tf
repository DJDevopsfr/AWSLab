data "aws_ami" "windows2022" {
  most_recent = true
  owners      = ["amazon"]
  filter {
    name   = "name"
    values = ["Windows_Server-2022-English-Full-Base-*"]
  }
}

resource "aws_instance" "dc01" {
  ami                    = data.aws_ami.windows2022.id
  instance_type          = "t3.large"
  subnet_id              = aws_subnet.private.id
  private_ip             = "10.0.10.10"
  vpc_security_group_ids = [aws_security_group.dc01.id]
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name
  
  user_data = <<-EOF
    <powershell>
    # Log pour vérifier que ça a tourné
    Start-Transcript -Path "C:\\UserData.log" -Force

    # 1. On renomme et on fixe l'IP DNS sur lui-même
    Rename-Computer -NewName "DC01" -Force
    Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.0.10.10"

    # 2. On installe les rôles AD + DNS
    Install-WindowsFeature AD-Domain-Services, DNS -IncludeManagementTools

    # 3. On crée la forêt lab.local
    $SecurePassword = ConvertTo-SecureString "Lab@2026!" -AsPlainText -Force
    Install-ADDSForest `
      -DomainName "lab.local" `
      -DomainNetbiosName "LAB" `
      -SafeModeAdministratorPassword $SecurePassword `
      -InstallDns:$true `
      -Force:$true

    # 4. Après le reboot automatique, on crée les OU et users
    # Ce bout va tourner après le reboot grâce à une tâche planifiée
    $ScriptBlock = {
      Start-Sleep -Seconds 60
      Import-Module ActiveDirectory
      New-ADOrganizationalUnit -Name "Citrix" -Path "DC=lab,DC=local" -ProtectedFromAccidentalDeletion $false
      New-ADOrganizationalUnit -Name "Users" -Path "OU=Citrix,DC=lab,DC=local" -ProtectedFromAccidentalDeletion $false
      New-ADOrganizationalUnit -Name "Servers" -Path "OU=Citrix,DC=lab,DC=local" -ProtectedFromAccidentalDeletion $false

      $UserPassword = ConvertTo-SecureString "Test@2026!" -AsPlainText -Force
      New-ADUser -Name "testuser" -SamAccountName "testuser" -UserPrincipalName "testuser@lab.local" `
        -Path "OU=Users,OU=Citrix,DC=lab,DC=local" -AccountPassword $UserPassword -Enabled $true
      New-ADUser -Name "admin" -SamAccountName "admin" -UserPrincipalName "admin@lab.local" `
        -Path "OU=Users,OU=Citrix,DC=lab,DC=local" -AccountPassword $UserPassword -Enabled $true
      Add-ADGroupMember -Identity "Domain Admins" -Members "admin"
    }

    # On crée une tâche qui lance ce script au prochain démarrage
    $Action = New-ScheduledTaskAction -Execute "powershell.exe" -Argument "-ExecutionPolicy Bypass -Command {$ScriptBlock}"
    $Trigger = New-ScheduledTaskTrigger -AtStartup
    Register-ScheduledTask -TaskName "Setup-Lab-AD" -Action $Action -Trigger $Trigger -RunLevel Highest -User "SYSTEM" -Force

    Stop-Transcript
    </powershell>
    <persist>true</persist>
  EOF
  
  
  tags = { Name = "DC01-AD-DNS" }
}

resource "aws_instance" "cc01" {
  ami                    = data.aws_ami.windows2022.id
  instance_type          = "t3.medium"
  subnet_id              = aws_subnet.private.id
  private_ip             = "10.0.10.11"
  vpc_security_group_ids = [aws_security_group.cc01.id]
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name
  tags = { Name = "CC01-CloudConnector" }
}

resource "aws_instance" "vda01" {
  ami                    = data.aws_ami.windows2022.id
  instance_type          = "t3.large"
  subnet_id              = aws_subnet.private.id
  private_ip             = "10.0.10.20"
  vpc_security_group_ids = [aws_security_group.vda01.id]
  iam_instance_profile   = data.aws_iam_instance_profile.lab.name
  tags = { Name = "VDA01" }
}