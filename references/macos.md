# macOS

Not yet run for real through this skill. The configs are the user's own and in daily use; the order here is researched. Add what you
learn to lessons.md.

The Mac came first: the Linux setup is a translation of it. If this Mac already has the config, change as little as possible.

## Order

1. `xcode-select --install` (the user confirms a window). Then Homebrew, from brew.sh: it's the one installer script that's fine, because
   it's the official way. The user has to type the password, so let them run it.
2. `bash scripts/terminal.sh system`, then `user`, then `check`. No root needed.
3. **OmniWM:** `brew install --cask omniwm` (stable, not `omniwm@canary`). `git clone https://github.com/devprjl/omniwm-config ~/github/omniwm-config`, then
   `ln -s ~/github/omniwm-config ~/.config/omniwm`. **Read the CLAUDE.md in it before touching anything.** It has hard rules and many
   measured details.
4. **Rex** is the terminal. Download it from superlogical.com/rex/download (macOS 15 or later). `assets/rex/init.lua` goes to `~/.config/rex/init.lua`; if there's
   one already, keep the user's. Appearance follows the system: `rex do client.setting.interface.appearance.scheme value=auto`.
   Can't get Rex? Ghostty next, with the same binds. kitty also works: `terminal.sh` turns Alt into Cmd by itself.
5. Zed: `assets/zed` to `~/.config/zed`.
6. Safari with uBlock Origin Lite from the App Store. The user installs it and turns it on in Safari's settings.
7. Colima and the docker command line. `colima start` by hand, no login item.

## Permissions

macOS lets only the user grant these, in System Settings > Privacy & Security. Say exactly which app and which switch, all in one go:
Accessibility for OmniWM. Screen Recording for OmniWM, only for the sliding workspaces.

## Settings to offer

Dock hidden without a delay, fast key repeat (`KeyRepeat`, `InitialKeyRepeat`), no press-and-hold accents (`ApplePressAndHoldEnabled false`, or
holding J in Neovim does nothing), extensions and hidden files shown in Finder, highest refresh rate. Note each old value first.

## Differences

- **Option belongs to OmniWM**, so Alt+J/K in Neovim (move line) doesn't arrive. Add Ctrl+Shift+J/K on the Mac and list it under "Different".
- Ctrl+arrows belong to Mission Control. The Neovim config already uses Shift+arrows to resize.
- Close is still Option+C there. Offer Q, as everywhere else; that moves the drop-down terminal, which is on Option+Q now.
- No valgrind, strace, perf or rr. Use Instruments, `leaks`, `sample`, `lldb`, or a Linux container.
- Apple's clang is what `gcc` starts. Real gcc is `gcc-15` or similar from Homebrew.
- Leave SIP, Gatekeeper and FileVault on.
