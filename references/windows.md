# Windows

Run for real in January 2027: Windows 11 Home 26H2 on a desktop PC (Ryzen, Radeon), with Arch in WSL2. Not proven yet: the hidden WSL start and
the hidden taskbar after a new sign-in, Win+Esc, clicks in the bar, Win+Shift+Q, and GlazeWM next to VALORANT. `admin.ps1` and `wsl-arch.sh` are tidied copies of the scripts that
ran; these copies haven't run themselves. Everything else here worked.

## First question: how to work?

- **Native desktop + WSL2 (recommend this).** Tiling, launcher and terminal are Windows programs. Shell, Neovim, Docker and compilers run in Linux, so they
  behave exactly as on the Linux PC and `terminal.sh` does the whole job. Code belongs inside Linux (`~/github`), not under `/mnt/c`, which is very slow.
- **Windows only.** For Windows programs, or PCs where virtualization isn't possible. Neovim, eza, bat, fd, ripgrep, fzf, zoxide, delta, lazygit and mise all have
  Windows versions (winget). PowerShell 7 instead of zsh. No strace, valgrind or perf. Compilers: Visual Studio Build Tools (closed: ask) or MSYS2.

Claude Code itself may run in Windows or in WSL. From WSL you reach Windows with `powershell.exe` and `winget.exe`.

## Order

1. Windows Update first, including drivers. Restart.
2. Restore point, then clean up (below).
3. Run `assets/windows/admin.ps1` elevated, once: Win+L, the lock task, diagnostics, Git, GitHub CLI, GlazeWM with Zebar. Then as the normal user with winget:
   `Flow-Launcher.Flow-Launcher`, `ZedIndustries.Zed`, and Obsidian if wanted. Check ids with `winget show` first: names get imitated.
4. `wsl --install --no-distribution` (administrator). Rename the PC in the same go, then **one restart** covers both. Ask the user to do it; they return with `claude --continue`.
5. Font: `IosevkaNerdFontMono-*.ttf` from the nerd-fonts release (compare the published digest) to `%LOCALAPPDATA%\Microsoft\Windows\Fonts`, plus an entry for each in
   `HKCU\Software\Microsoft\Windows NT\CurrentVersion\Fonts`. No administrator needed.
6. `glazewm.yaml` to `%USERPROFILE%\.glzr\glazewm\config.yaml`, `theme.cs`, `winkey.cs` and `lock.ps1` to `%USERPROFILE%\.glzr\respawn\`.
7. Bar and taskbar, see "Zebar".
8. Windows Terminal: *merge* `terminal.json` into the existing settings, since the profile list is generated per machine. An existing key with the same combination has to go.
   Default profile: the WSL distro. WSL writes its GUID to `%LOCALAPPDATA%\Microsoft\Windows Terminal\Fragments\Microsoft.WSL`.
9. WSL, see below.
10. Start at sign-in: GlazeWM (`glazewm.exe start`; it starts Zebar itself) and Flow Launcher as shortcuts in the Startup folder, and the hidden WSL start.
11. Highest resolution and refresh rate in the display settings.
12. SSH: a separate new key in Windows and in WSL. Show only the `.pub` files and never read the private ones.

## WSL: fast, and not eating the disk

- `assets/windows/wslconfig` to `%USERPROFILE%\.wslconfig` **before** installing the distro. `instanceIdleTimeout=-1` matters most: WSL is only slow because it shuts down when idle.
- The user chose Arch with yay (not Fedora) on a drive of its own:
  `wsl --install archlinux --name <name> --location D:\<name> --vhd-size 400GB --no-launch`. The size is a cap; a full setup uses about 7 GB.
- Then `scripts/wsl-arch.sh <user> <hostname>` as root, `wsl --terminate <name>`, and `terminal.sh user` as the user. It sets `appendWindowsPath=false`, because Windows folders in
  PATH slow zsh down. Link the few Windows programs needed (`clip.exe`, `explorer.exe`, `powershell.exe`) into `~/.local/bin`.
- Hidden start, in `HKCU\Software\Microsoft\Windows\CurrentVersion\Run`:
  `conhost.exe --headless wsl.exe -d <name> --exec /usr/bin/true` (full paths). No window appears and the distro stays up.
- Measured: 0.08 s for a command, 0.12 s for a ready zsh. Measure again with `Measure-Command`. Don't terminate the distro for a test while the user has a shell open.
- Sudo without a password is fine here: `wsl -u root` gives root anyway. Say so.

## Zebar

`assets/windows/zebar` goes to `%USERPROFILE%\.glzr\zebar`. It's the user's OmniWM bar in black and red: Arch disc (opens a terminal), workspaces with a sliding underline; on the right
light/dark, Bluetooth, sound (click mutes, scroll changes, right-click opens settings), network and a 12-hour clock. Icons are SVG on one 18 px grid, because font icons came out uneven and blurry.

Replace `@HOME@` in `bar.html` and `zpack.json` with the home folder, written with forward slashes. The library isn't bundled. Fetch it once next to `bar.html`, so the bar never loads code from the internet at sign-in:

    curl -fsSL https://esm.sh/zebar@3.0.3/es2022/zebar.bundle.mjs -o zebar.js

The schemas and a sample pack are in `C:\Program Files\glzr.io\Zebar\_up_\_up_\resources`. A program started by a click must be listed under `privileges` in `zpack.json`.
Taskbar on auto-hide: `SHAppBarMessage` with `ABM_SETSTATE` (no Explorer restart), and byte 8 of `Settings` in `Explorer\StuckRects3` set to 3.
Look at a zoomed screenshot of the bar before you call it done.

## Wiping another system from a second disk

Only after a clear yes that nothing on it is needed. Disk numbers can change, so the script finds the disk by model, serial, size and Linux partition types, and stops if it's a boot or
system disk, if C: is on it, or if the Windows disk has no EFI partition of its own. Save `bcdedit /export` and `bcdedit /enum firmware` first. After `Clear-Disk`, delete only the
firmware entry whose path is `\EFI\<that distro>\` and put `{bootmgr}` first. Check BitLocker before touching boot entries.

## Games and anti-cheat (Riot Vanguard)

Look, don't change: Secure Boot, TPM 2.0 (`tpmtool getdeviceinformation`), VBS and HVCI (`Win32_DeviceGuard`: status 2, service 2), IOMMU (property 3), UEFI, GPT. Riot's page:
support.riotgames.com/riot/performance/vanguard-security-requirements. A stopped `vgk` driver with manual start fits On-Demand mode. WSL2 uses the same hypervisor that
Memory Integrity needs, so don't turn virtualization off "for the game". Nobody has confirmed GlazeWM with Vanguard yet: let the user test. The bundled config ignores
VALORANT, Fortnite and Overwatch windows. `wsl --shutdown` frees all Linux memory.

## Win+L

Windows keeps Win+L for locking, and here Super+L means "focus right". Ask:
- **Free it (the user's choice):** `DisableLockWorkstation` = 1, active after signing out and in. Locking moves to Win+Esc. Only an administrator may write that policy, even under
  HKCU, so `lock.ps1` starts the task `respawn-lock` that `admin.ps1` creates. Side effects: "Lock" disappears from the Start menu, and while GlazeWM isn't running
  neither Win+L nor Win+Esc locks; then use `schtasks /run /tn respawn-lock`. Company PCs often forbid it: don't work around that.
- **Leave it:** Win+Right as an extra key for "focus right". One key differs from the other machines.

Win+Shift+Q quits GlazeWM and the bar; start it again from the launcher. GlazeWM takes over other Win shortcuts too, such as Win+E, Win+V and Win+1 to 0. That's intended. Clipboard history is lost on Win+V, so ask for another key.

## Light/dark everywhere

`theme.cs` (compile it with the command in its header) is behind the bar's moon icon and Win+Shift+T. It flips Windows and tells all windows at once. Tested both ways with the bar,
Windows Terminal, Neovim, Claude Code, Obsidian and Zed (`assets/zed` to `%AppData%\Zed`; the first run forgot it). Windows Terminal doesn't report the change to programs inside it, so
`theme.cs` sends running Neovims SIGUSR1 and `system_theme.lua` asks for the background again. It doesn't start WSL for that. Obsidian needs the base color scheme "Adapt to system",
Claude Code the theme `auto`, Firefox the theme "System theme - auto". Discord has its own setting; Steam and Spotify are always dark.

## Start menu opens after a fast shortcut

GlazeWM swallows the second key, so when Win is released quickly Windows sees only a tap on Win and opens Start (glazewm issue 1215, open in January 2027; check if it's fixed).
The user wants both: shortcuts, and Start on a plain tap. `assets/windows/winkey.cs` does that: it sends an unused key once per shortcut. Put it in `%USERPROFILE%\.glzr\respawn`
and compile it there with the command in its header; no download needed. `glazewm.yaml` starts and stops it. Measured with simulated presses: 9 of 16 opened Start without it, 0 of 16
with it, plain tap 3 of 3. It removes its keyboard hook while VALORANT runs. Testing needs Win released *before* the other key, otherwise the bug hardly shows.

## Obsidian

The notes are a private repository of the user with its own `CLAUDE.md`; follow that. Clone it to the real `%USERPROFILE%\Documents\Obsidian`, which the notes' own skill expects. **Not** the
Documents folder Windows shows if OneDrive has taken it over: two sync tools on one Git folder cause damage. Turn `core.autocrlf` off in that clone. Its scripts need `python3` and ripgrep.

## Clean up

Show the list from detect, sorted into *remove*, *your choice*, *keep*. Usual candidates: games and trials, Clipchamp, News, Weather, Solitaire, "Get Help", Tips, Teams for home,
the maker's own extras (McAfee, Norton, "assistant" programs), Copilot, OneDrive **only** after checking that no files live only in it.
Also ads and suggestions in Start, Settings and on the lock screen, the advertising id, optional diagnostic data, unneeded startup programs.

**Always keep:** Microsoft Defender, Windows Update, the Store (winget needs it), WebView2, .NET and Visual C++ runtimes, drivers, and the maker's tool for BIOS or fans.

Win11Debloat (MIT, maintained) can do most of it. Read the script first, run it with chosen options rather than its default, and only what was approved. No "all in one tweaks"
that switch off Defender, updates or services: they break things months later.
Caches: Windows' own Storage Sense or Disk Cleanup.

## Not possible here

No scratchpad, swap split, equal sizes, stack or scrolling layout in GlazeWM. Windows has its own overview (Win+Tab). The fade when switching light/dark is missing. Some
older programs only notice a theme change after a restart. Say so in the checklist.
