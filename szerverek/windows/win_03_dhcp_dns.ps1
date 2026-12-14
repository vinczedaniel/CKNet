Add-DhcpServerInDC -DnsName "BP-WINSRV.boxflow.local" -IPAddress 10.1.100.10
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\ServerManager\Roles\12" -Name ConfigurationState -Value 2

$Hatokorok = @(
    @("BP-VEZETES",       "10.1.10.0", "10.1.10.100", "10.1.10.199", "10.1.10.1"),
    @("BP-ADMIN",         "10.1.20.0", "10.1.20.100", "10.1.20.199", "10.1.20.1"),
    @("BP-IT",            "10.1.30.0", "10.1.30.100", "10.1.30.199", "10.1.30.1"))
foreach ($h in $Hatokorok) {
    Add-DhcpServerv4Scope -Name $h[0] -StartRange $h[2] -EndRange $h[3] `
        -SubnetMask 255.255.255.0 -LeaseDuration 8.00:00:00 -State Active
    Set-DhcpServerv4OptionValue -ScopeId $h[1] -Router $h[4] `
        -DnsServer 10.1.100.10 -DnsDomain "boxflow.local"
}
Add-DhcpServerv4ExclusionRange -ScopeId 10.1.20.0 -StartRange 10.1.20.50 -EndRange 10.1.20.50

Add-DnsServerForwarder -IPAddress 8.8.8.8
Add-DnsServerResourceRecordA -ZoneName "boxflow.local" -Name "bp-linsrv" -IPv4Address 10.1.100.20
Add-DnsServerResourceRecordA -ZoneName "boxflow.local" -Name "bp-prn01" -IPv4Address 10.1.20.50
Add-DnsServerResourceRecordCName -ZoneName "boxflow.local" -Name "csomag" -HostNameAlias "bp-linsrv.boxflow.local"
Add-DnsServerPrimaryZone -Name "boxflow.hu" -ReplicationScope "Forest"
Add-DnsServerResourceRecordA -ZoneName "boxflow.hu" -Name "www" -IPv4Address 10.1.100.20
foreach ($net in "10.1.10","10.1.20","10.1.30","10.1.100","10.2.10","10.2.20","10.3.10","10.3.20") {
    Add-DnsServerPrimaryZone -NetworkId "$net.0/24" -ReplicationScope "Forest"
}
Write-Host "DHCP es DNS kesz." -ForegroundColor Green
