# Read-only look at a Windows machine. Changes nothing, needs no administrator rights.
# Run: powershell -ExecutionPolicy Bypass -File detect.ps1
# Prints no user names, addresses or serial numbers.
$ErrorActionPreference = 'SilentlyContinue'
function H($t) { "`n== $t" }

H 'system'
$os = Get-CimInstance Win32_OperatingSystem
"$($os.Caption) $($os.Version), $($os.OSArchitecture)"
$cs = Get-CimInstance Win32_ComputerSystem
"model: $($cs.Manufacturer) $($cs.Model); memory: $([math]::Round($cs.TotalPhysicalMemory/1GB)) GB; hypervisor present: $($cs.HypervisorPresent)"
Get-CimInstance Win32_Processor | ForEach-Object { "cpu: $($_.Name); threads: $($_.NumberOfLogicalProcessors); virtualization enabled: $($_.VirtualizationFirmwareEnabled)" }
"battery: $([bool](Get-CimInstance Win32_Battery))"
"administrator: $(([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators'))"

H 'graphics and screens'
Get-CimInstance Win32_VideoController | ForEach-Object { "$($_.Name): $($_.CurrentHorizontalResolution)x$($_.CurrentVerticalResolution)@$($_.CurrentRefreshRate), highest refresh $($_.MaxRefreshRate)" }

H 'disk'
Get-Volume | Where-Object DriveLetter | ForEach-Object { "$($_.DriveLetter): $($_.FileSystem) $([math]::Round($_.SizeRemaining/1GB)) GB free of $([math]::Round($_.Size/1GB)) GB" }

H 'package managers and WSL'
foreach ($c in 'winget','scoop','choco','mise','wsl') { if (Get-Command $c) { "yes  $c" } else { "no   $c" } }
if (Get-Command wsl) { (wsl --list --verbose) -replace "`0", '' }

H 'tools'
foreach ($c in 'wt','pwsh','nvim','git','gh','eza','bat','fd','rg','fzf','zoxide','delta','lazygit','lazydocker','btop','node','pnpm','python','rustc','go','clang','cl','cmake','ninja','docker','tailscale','ollama','glazewm','zebar','zed','code') {
  $x = Get-Command $c | Select-Object -First 1
  if ($x) { "yes  $c" } else { "no   $c" }
}

H 'preinstalled store apps (candidates for the checklist)'
Get-AppxPackage | Where-Object { -not $_.IsFramework -and -not $_.NonRemovable -and $_.SignatureKind -ne 'System' } | Sort-Object Name | ForEach-Object Name

H 'installed programs'
Get-ItemProperty 'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*','HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*' |
  Where-Object DisplayName | Sort-Object DisplayName -Unique | ForEach-Object { "$($_.DisplayName) | $($_.Publisher)" }

H 'starts by itself'
Get-CimInstance Win32_StartupCommand | ForEach-Object { "$($_.Name) ($($_.Location))" }

H 'settings that matter here'
$p = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
"Win+L lock turned off: $($p.DisableLockWorkstation -eq 1)"
$t = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
"apps use light theme: $($t.AppsUseLightTheme -eq 1)"

H 'existing configs'
foreach ($p in "$HOME\.gitconfig","$HOME\.ssh","$HOME\.glzr","$env:LOCALAPPDATA\nvim","$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json","$HOME\.wslconfig") { if (Test-Path $p) { $p.Replace($HOME, '~') } }

H 'caches'
foreach ($p in $env:TEMP, "$env:SystemRoot\Temp") { "$($p.Replace($HOME, '~')): $([math]::Round((Get-ChildItem $p -Recurse -Force -File | Measure-Object Length -Sum).Sum/1MB)) MB" }
