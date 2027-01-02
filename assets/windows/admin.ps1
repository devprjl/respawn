# The steps that need an administrator: free Win+L, a task that can still lock, required diagnostics only, machine-wide apps.
# Run elevated: Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile -ExecutionPolicy Bypass -File <this file>'
# The prompt can open behind other windows and time out. Show a small window on top first, then ask.
$ErrorActionPreference = 'Stop'
$k = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null }
New-ItemProperty $k -Name DisableLockWorkstation -Value 1 -PropertyType DWord -Force | Out-Null

# The command is fixed inside the task: never point an elevated task at a script the user can edit.
$cmd = "Set-ItemProperty '$k' DisableLockWorkstation 0 -Type DWord; rundll32.exe user32.dll,LockWorkStation; Start-Sleep 2; Set-ItemProperty '$k' DisableLockWorkstation 1 -Type DWord"
$action = New-ScheduledTaskAction -Execute "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" -Argument "-NoProfile -WindowStyle Hidden -Command `"$cmd`""
$who = New-ScheduledTaskPrincipal -UserId "$env:USERDOMAIN\$env:USERNAME" -LogonType Interactive -RunLevel Highest
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -ExecutionTimeLimit (New-TimeSpan -Minutes 1)
Register-ScheduledTask -TaskName 'respawn-lock' -Action $action -Principal $who -Settings $set -Force | Out-Null

$d = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection'
if (-not (Test-Path $d)) { New-Item $d -Force | Out-Null }
New-ItemProperty $d -Name AllowTelemetry -Value 1 -PropertyType DWord -Force | Out-Null

foreach ($id in 'Git.Git', 'GitHub.cli', 'glzr-io.glazewm') {   # the GlazeWM installer brings Zebar along
    winget install --id $id -e --source winget --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
    "$id exit code: $LASTEXITCODE"
}
