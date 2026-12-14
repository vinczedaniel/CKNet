$Mentes = New-WBPolicy
Add-WBSystemState -Policy $Mentes
Add-WBBareMetalRecovery -Policy $Mentes
Add-WBVolume -Policy $Mentes -Volume (Get-WBVolume -VolumePath "C:")
Add-WBVolume -Policy $Mentes -Volume (Get-WBVolume -VolumePath "D:")
$Cel = New-WBBackupTarget -VolumePath "E:"
Add-WBBackupTarget -Policy $Mentes -Target $Cel
Set-WBSchedule -Policy $Mentes -Schedule 23:00
Set-WBPolicy -Policy $Mentes -Force

Write-Host "Napi mentes beutemezve 23:00-ra (E: lemez)." -ForegroundColor Green

New-Item -ItemType Directory -Path "D:\Mentes" -Force | Out-Null
New-SmbShare -Name 'Mentes$' -Path "D:\Mentes" -FullAccess "BOXFLOW\Domain Admins"
