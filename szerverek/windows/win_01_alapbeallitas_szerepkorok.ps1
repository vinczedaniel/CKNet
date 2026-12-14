param([switch]$Promote)

if (-not $Promote) {
    $nic = (Get-NetAdapter | Where-Object Status -eq "Up" | Select-Object -First 1).Name
    New-NetIPAddress -InterfaceAlias $nic -IPAddress 10.1.100.10 -PrefixLength 24 -DefaultGateway 10.1.100.1
    New-NetIPAddress -InterfaceAlias $nic -IPAddress 2001:DB8:B0F:1100::10 -PrefixLength 64
    Set-DnsClientServerAddress -InterfaceAlias $nic -ServerAddresses 127.0.0.1

     Install-WindowsFeature AD-Domain-Services, DNS, DHCP, FS-FileServer, `
         Print-Server, Windows-Server-Backup, GPMC, RSAT-AD-Tools -IncludeManagementTools

    Rename-Computer -NewName "BP-WINSRV" -Restart
}
else {
    $DSRM = Read-Host "DSRM jelszo" -AsSecureString
    Install-ADDSForest -DomainName "boxflow.local" -DomainNetbiosName "BOXFLOW" `
        -ForestMode WinThreshold -DomainMode WinThreshold `
        -InstallDns -SafeModeAdministratorPassword $DSRM -Force
}
