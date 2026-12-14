Import-Module GroupPolicy
$Root = "OU=BoxFlow,DC=boxflow,DC=local"

New-Item -ItemType Directory -Path "D:\Telepitok" -Force | Out-Null
New-SmbShare -Name "Telepitok" -Path "D:\Telepitok" -ReadAccess "BOXFLOW\Domain Computers","BOXFLOW\Domain Users"

New-GPO -Name "BF-Szoftvertelepites" -Comment "7-Zip, Firefox MSI kiosztas"
New-GPLink -Name "BF-Szoftvertelepites" -Target "OU=Szamitogepek,$Root"
New-GPO -Name "BF-Meghajtok"
New-GPLink -Name "BF-Meghajtok" -Target "OU=Felhasznalok,$Root"

Add-PrinterPort -Name "IP_10.1.20.50" -PrinterHostAddress "10.1.20.50"
Add-Printer -Name "BP-PRN01" -DriverName "Microsoft PCL6 Class Driver" -PortName "IP_10.1.20.50" -Shared -ShareName "BP-PRN01" -Published
New-GPO -Name "BF-Nyomtato"
New-GPLink -Name "BF-Nyomtato" -Target "OU=Budapest,OU=Felhasznalok,$Root"

New-GPO -Name "BF-Biztonsag"
New-GPLink -Name "BF-Biztonsag" -Target $Root
Set-GPRegistryValue -Name "BF-Biztonsag" -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" -ValueName "ScreenSaveTimeOut" -Type String -Value "600"
Set-GPRegistryValue -Name "BF-Biztonsag" -Key "HKCU\Software\Policies\Microsoft\Windows\Control Panel\Desktop" -ValueName "ScreenSaverIsSecure" -Type String -Value "1"
Set-ADDefaultDomainPasswordPolicy -Identity boxflow.local -MinPasswordLength 10 -ComplexityEnabled $true -MaxPasswordAge 90.00:00:00 -LockoutThreshold 5
Write-Host "GPO-k letrehozva. Az MSI-csomagokat a GPMC-ben kell hozzarendelni." -ForegroundColor Yellow
