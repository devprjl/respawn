# Windows

Not yet run for real through this skill. The bundled files follow the official formats (GlazeWM 3.10, the Windows Terminal schema), but nobody has
tested them on a real PC. Test each part before you build on it, and add what you learn to lessons.md.

## First question: how to work?

- **Native desktop + WSL2 (recommend this).** Tiling, launcher and terminal are Windows programs. Shell, Neovim, Docker and compilers run in Linux, so they
  behave exactly as on the Linux PC and `terminal.sh` does the whole job. Code belongs inside Linux (`~/github`), not under `/mnt/c`, which is very slow.
- **Windows only.** For Windows programs, or PCs where virtualization isn't possible. Neovim, eza, bat, fd, ripgrep, fzf, zoxide, delta, lazygit and mise all have
  Windows versions (winget). PowerShell 7 instead of zsh. No strace, valgrind or perf. Compilers: Visual Studio Build Tools (closed: ask) or MSYS2.

Claude Code itself may run in Windows or in WSL. From WSL you reach Windows with `powershell.exe` and `winget.exe`.

## Order

1. Windows Update first, including drivers. Restart. Create a restore point (needs administrator).
2. Clean up (next part).
3. `winget install` with exact ids: `glzr-io.glazewm`, `Flow-Launcher.Flow-Launcher`, `Microsoft.WindowsTerminal`, `Git.Git`, `Mozilla.Firefox`, `ZedIndustries.Zed`.
   Check every id with `winget show` before installing: names get imitated.
4. Font: IosevkaNerdFontMono files from the nerd-fonts release.
5. `assets/windows/glazewm.yaml` to `%userprofile%\.glzr\glazewm\config.yaml`; `theme-switch.ps1` and `lock.ps1` to `%userprofile%\.glzr\respawn\`.
6. Terminal: ask, see tools.md. For Windows Terminal, *merge* `assets/windows/terminal.json` into the existing settings: the profile list there is generated
   per machine. Default profile: the WSL distro.
7. WSL2: `wsl --install -d <distro>`, restart, then `terminal.sh` inside it. Fedora if it's offered, to match the PC. For Docker without Docker Desktop:
   systemd on in `/etc/wsl.conf`.
8. Start with Windows: only GlazeWM and Flow Launcher.
9. Highest resolution and refresh rate in the display settings. Windows often leaves new screens at 60 Hz.

## Win+L

Windows keeps Win+L for locking, and here Super+L means "focus right". Ask:
- **Free it (recommended):** `DisableLockWorkstation` = 1 (DWORD) in `HKCU\Software\Microsoft\Windows\CurrentVersion\Policies\System`, then sign out and in. Locking moves to
  Win+Esc; `lock.ps1` allows it for a moment. Side effects: "Lock" disappears from the Start menu, and PowerToys Run is reported to stop working
  (Flow Launcher is used here). Company PCs often forbid it: don't work around that.
- **Leave it:** Win+Right as an extra key for "focus right". One key differs from the other machines.

GlazeWM takes over other Win shortcuts too, such as Win+E, Win+V and Win+1 to 0. That's intended. Clipboard history is lost on Win+V, so ask for another key.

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
