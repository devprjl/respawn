# Lessons

Things that went wrong once. Read before starting. Add to the end of a part, short: what happened, what to do.
No names, addresses, network names or serial numbers: this file is public.

## Working with this user
- A generated wallpaper went down very badly. Show real pictures and let them choose.
- Check resolution and refresh rate right away. The screen ran below its maximum and that was the first thing they noticed.
- A theme switch that takes a second "works" but isn't good enough.
- They edit configs themselves. Their version wins (close is Q because they changed it).

## Linux
- **App opens from the terminal but not from the launcher:** the desktop's environment didn't reach systemd and D-Bus. `XDG_SESSION_TYPE` was missing, and Obsidian
  crashed. The line with `dbus-update-activation-environment` in `hyprland.lua` fixes it.
- **Light mode is reported as "no preference"**, not "light". kitty therefore needs `no-preference-theme.auto.conf` with the light colors.
- **GTK apps stay dark:** run DMS's one-time GTK setup.
- **qt6ct** drags in KDE libraries. Use `QT_QPA_PLATFORMTHEME=gtk3`.
- **Generated terminal colors were unreadable.** kitty and Neovim templates in DMS stay off.
- **"highrr" can choose a lower resolution.** Write the exact mode for each screen.
- **kitty zoom** needs `stack` in `enabled_layouts`.
- **Removing a desktop** can take shared packages along: mark those as wanted first. Compare the dry run with a list of parts that must never go.
- **Secure Boot** stays on; signed kernels from the distro are enough.
- **`kill -0`** on root's process fails for a normal user. Test `/proc/PID` instead.
- A root step without a terminal: `pkexec bash script`. One script, one password prompt.

## Neovim
- `vim._core.ui2` in `options.lua` needs Neovim 0.12. Older versions stop with an error at start, so `terminal.sh` gets a newer one from mise.
- NvChad's plugins must be restored from `lazy-lock.json`, not updated, on a new machine.
- Terminals need to report color changes (mode 2031) for the automatic light/dark switch. Without it Neovim follows at the next start; `<leader>ub` switches by hand.

## Shell
- Don't alias over real commands. `ld` hid the linker.
- Debian names bat `batcat` and fd `fdfind`. The bundled `.zshrc` handles it.
- fzf's `--zsh` option needs 0.48.

## Windows
- Win+L can't be taken by a program. See windows.md.
- `DisableLockWorkstation` blocks every way of locking, not only the shortcut. That's why `lock.ps1` exists.
- **`lock.ps1` can't work as a normal user:** only an administrator may write `HKCU\...\Policies`. Create a scheduled task (`respawn-lock`, highest rights, command fixed inside
  the task) that allows locking, locks and blocks again. `lock.ps1` then only runs `schtasks /run /tn respawn-lock`.
- **Administrator prompts can stay hidden** behind other windows and time out as "canceled by the user". Show a small window on top first, then ask.
- The GlazeWM installer brings Zebar along. It needs `shell-exec zebar` in `startup_commands`.
- **WSL opens slowly** because it shuts down when idle: `instanceIdleTimeout=-1` under `[general]` in `.wslconfig`, and `appendWindowsPath=false` in `wsl.conf`.
- The user had the light/dark icon removed from the bar and wanted it back soon after: keep it, and make every app follow. Windows Terminal: `disableAnimations` on.
- HKCU startup entries are switched off reversibly in `Explorer\StartupApproved\Run` (first byte 3). Don't delete them.
- From PowerShell, quotes and pipes inside `wsl ... bash -c '...'` get torn apart; one broken command left an editor hanging. Put longer commands in a script file and run that.
- `wsl -d X -- cmd` goes through the login shell, `--exec` doesn't.

## Downloads
- GitHub allows 60 anonymous requests per hour. Many tools in a row can hit that ("HTTP 403"). Log in with `gh` first and set `GITHUB_TOKEN=$(gh auth token)`, or wait.
- Node from mise needs `libatomic`, which a minimal Arch doesn't have. `terminal.sh` installs it.
- In a tool without a real terminal, `eza` (the `ls` alias) can wait forever for a file list. Use `command ls` in scripts.
