# Lock the screen. If Win+L was turned off (DisableLockWorkstation = 1), locking is allowed for a moment first.
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
$off = (Get-ItemProperty $key -ErrorAction SilentlyContinue).DisableLockWorkstation -eq 1
if ($off) { Set-ItemProperty $key DisableLockWorkstation 0 -Type DWord }
rundll32.exe user32.dll,LockWorkStation
if ($off) { Start-Sleep 2; Set-ItemProperty $key DisableLockWorkstation 1 -Type DWord }
