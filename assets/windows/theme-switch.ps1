# Light <-> dark for Windows, its apps, the terminal and Neovim. No administrator rights needed.
$key = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize'
$light = [int]((Get-ItemProperty $key).AppsUseLightTheme -ne 1)
Set-ItemProperty $key AppsUseLightTheme $light -Type DWord
Set-ItemProperty $key SystemUsesLightTheme $light -Type DWord
# tell running programs, otherwise some notice only after a restart
Add-Type -Namespace DevSetup -Name Native -MemberDefinition '[DllImport("user32.dll", CharSet = CharSet.Auto)] public static extern IntPtr SendMessageTimeout(IntPtr h, uint m, UIntPtr w, string l, uint f, uint t, out UIntPtr r);'
$r = [UIntPtr]::Zero
[void][DevSetup.Native]::SendMessageTimeout([IntPtr]0xffff, 0x1A, [UIntPtr]::Zero, 'ImmersiveColorSet', 2, 200, [ref]$r)
