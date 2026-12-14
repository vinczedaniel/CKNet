Import-Module ActiveDirectory
$Domain   = "DC=boxflow,DC=local"
$Root     = "OU=BoxFlow,$Domain"
$Jelszo   = ConvertTo-SecureString "BoxFlow2026!" -AsPlainText -Force

New-ADOrganizationalUnit -Name "BoxFlow" -Path $Domain
foreach ($ou in "Felhasznalok","Szamitogepek","Csoportok","Szerverek") {
    New-ADOrganizationalUnit -Name $ou -Path $Root
}
$Telephelyek = @{
    "Budapest" = @("Vezetes","Adminisztracio","IT")
    "Gyor"     = @("Raktar","Iroda")
    "Csepel" = @("Diszpecser","Futar")
}
foreach ($t in $Telephelyek.Keys) {
    New-ADOrganizationalUnit -Name $t -Path "OU=Felhasznalok,$Root"
    New-ADOrganizationalUnit -Name $t -Path "OU=Szamitogepek,$Root"
    foreach ($r in $Telephelyek[$t]) {
        New-ADOrganizationalUnit -Name $r -Path "OU=$t,OU=Felhasznalok,$Root"
        New-ADGroup -Name "GG_$r" -GroupScope Global -GroupCategory Security `
                    -Path "OU=Csoportok,$Root"
    }
}

$DL = "DL_Kozos_R","DL_Kozos_RW","DL_Penzugy_RW","DL_Raktar_RW","DL_Raktar_R",
      "DL_Kiszallitas_RW","DL_Kiszallitas_R","DL_IT_FC"
foreach ($g in $DL) {
    New-ADGroup -Name $g -GroupScope DomainLocal -GroupCategory Security -Path "OU=Csoportok,$Root"
}
Add-ADGroupMember DL_Kozos_R        -Members GG_Raktar,GG_Iroda,GG_Diszpecser,GG_Futar
Add-ADGroupMember DL_Kozos_RW       -Members GG_Vezetes,GG_Adminisztracio,GG_IT
Add-ADGroupMember DL_Penzugy_RW     -Members GG_Vezetes,GG_Adminisztracio
Add-ADGroupMember DL_Raktar_RW      -Members GG_Raktar,GG_Iroda
Add-ADGroupMember DL_Raktar_R       -Members GG_Vezetes
Add-ADGroupMember DL_Kiszallitas_RW -Members GG_Diszpecser
Add-ADGroupMember DL_Kiszallitas_R -Members GG_Futar,GG_Vezetes
Add-ADGroupMember DL_IT_FC          -Members GG_IT

$Felhasznalok = @(
    @("Kovacs","Anna","Budapest","Vezetes"),
    @("Szabo","Peter","Budapest","Adminisztracio"),
    @("Toth","Gabor","Budapest","IT"),
    @("Nagy","Eszter","Gyor","Raktar"),
    @("Horvath","Bence","Gyor","Iroda"),
    @("Varga","Zoltan","Csepel","Diszpecser"),
    @("Kiss","Mate","Csepel","Futar"))
foreach ($f in $Felhasznalok) {
    $sam = ("{0}.{1}" -f $f[1], $f[0]).ToLower()
    New-ADUser -Name "$($f[0]) $($f[1])" -GivenName $f[1] -Surname $f[0] `
        -SamAccountName $sam -UserPrincipalName "$sam@boxflow.local" `
        -Path "OU=$($f[3]),OU=$($f[2]),OU=Felhasznalok,$Root" `
        -AccountPassword $Jelszo -ChangePasswordAtLogon $true -Enabled $true `
        -HomeDrive "H:" -HomeDirectory "\\BP-WINSRV\Home$\$sam"
    Add-ADGroupMember "GG_$($f[3])" -Members $sam

}

$Megosztasok = @{
    "Kozos"        = @(@("DL_Kozos_R","ReadAndExecute"),@("DL_Kozos_RW","Modify"))
    "Penzugy"      = @(@("DL_Penzugy_RW","Modify"))
    "Raktar"       = @(@("DL_Raktar_RW","Modify"),@("DL_Raktar_R","ReadAndExecute"))
    "Kiszallitas" = @(@("DL_Kiszallitas_RW","Modify"),@("DL_Kiszallitas_R","ReadAndExecute"))
    "IT"           = @(@("DL_IT_FC","FullControl"))
}
foreach ($m in $Megosztasok.Keys) {
    $ut = "D:\Megosztasok\$m"
    New-Item -ItemType Directory -Path $ut -Force | Out-Null
    $acl = Get-Acl $ut
    $acl.SetAccessRuleProtection($true, $false)        # öröklés tiltása
    $acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(
         "BOXFLOW\Domain Admins","FullControl","ContainerInherit,ObjectInherit","None","Allow")))
    foreach ($jog in $Megosztasok[$m]) {
         $acl.AddAccessRule((New-Object Security.AccessControl.FileSystemAccessRule(
             "BOXFLOW\$($jog[0])",$jog[1],"ContainerInherit,ObjectInherit","None","Allow")))
    }
    Set-Acl $ut $acl
    New-SmbShare -Name $m -Path $ut -FullAccess "BOXFLOW\Domain Users" `
                  -FolderEnumerationMode AccessBased
}
New-Item -ItemType Directory -Path "D:\Home" -Force | Out-Null
New-SmbShare -Name 'Home$' -Path "D:\Home" -FullAccess "BOXFLOW\Domain Users"

Write-Host "AD szerkezet, csoportok, felhasznalok es megosztasok kesz." -ForegroundColor Green
