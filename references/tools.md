# Tools

Checked: December 2026. Recheck the big choices on every run (SKILL.md, step 2). "Closed" means closed source: always ask.

## Terminal app

**Rex first, always, wherever a finished app for this system exists.** The user decided this, so don't ask about it again. Look at
superlogical.com/rex/download on every run, because this changes quickly. In December 2026:
- macOS: stable, for everyone, macOS 15 or later. A disk image from that page; there was no Homebrew package.
- Windows: app in testing by invitation, public release expected early 2027. Once it's public, it's the default there.
- Linux: only the server. An app is planned for 2027. Once it's out, it's the default there.

It's free, but the pages don't name an open-source license. Mention that once, don't make it a question. The user's binds are in `assets/rex/init.lua`
(exactly as on their Mac), which goes to `~/.config/rex/init.lua`, or `%AppData%\rex\init.lua` on Windows; replace `cmd` with
`alt` there. Check with `rex config check`.

After Rex, the user named Ghostty, Alacritty, kitty and WezTerm.

| System | Now | Why |
|---|---|---|
| macOS | Rex, then Ghostty (same engine, same feel) | the config started in Ghostty |
| Linux | kitty | tabs, splits, resize mode and sessions are all bundled in `assets/kitty` and tested |
| Windows | Windows Terminal (used and tested, January 2027) | kitty has no Windows version and Ghostty no official one. Windows Terminal (MIT) is maintained, preinstalled and bundled here. WezTerm (MIT) can do a resize mode and sessions, but its last stable release is from 2024 |

Alacritty has no tabs or splits, so it only fits together with tmux or zellij.

## Desktop

| Purpose | Linux | macOS | Windows |
|---|---|---|---|
| Tiling | Hyprland (BSD) | OmniWM (GPL), user's config: github.com/devprjl/omniwm-config. Fallback AeroSpace (MIT) | GlazeWM (GPL). Not komorebi: not a standard open-source license |
| Bar, notifications, lock, menus | DMS (Dux Modular Shell) | OmniWM's own bar | Zebar (GPL) with the bundled bar, taskbar on auto-hide |
| Launcher | fuzzel | Spotlight and OmniWM's palette | Flow Launcher (MIT) |
| Login | greetd with the DMS greeter | - | - |
| Files, PDF, pictures, video | Nautilus, Papers, Loupe, mpv | built in | built in, mpv |
| Screenshots | grim, slurp, swappy | built in | built in |

## Command line, everywhere

Installed by `scripts/terminal.sh`: zsh with autosuggestions and syntax highlighting, Neovim, tree-sitter, lazygit, lazydocker,
git, delta, eza, bat, fd, ripgrep, fzf, zoxide, btop, duf, glow, hyperfine, hexyl, mise.
Extra on Linux: nvtop, wl-clipboard, playerctl.

## Languages

mise keeps them current without touching the system: Node LTS, pnpm, Python, Rust stable, Go. Neovim's language servers come
through Mason: Lua, Python, TypeScript, Rust, HTML, CSS, Prisma. clangd comes from the system.

## C, C++ and systems work

`terminal.sh` installs: gcc, clang and its tools, gdb, lldb, cmake, ninja, ccache, mold, bear, cppcheck, nasm, valgrind,
strace, ltrace, memory checkers. Offer on a Linux PC as well: perf, bpftrace, bpftool, rr, radare2, ImHex, QEMU, kernel headers.
strace, ltrace, perf, valgrind and rr don't exist on macOS or Windows. There use Instruments or WSL2, or a Linux container.

## Containers

| Linux | macOS | Windows |
|---|---|---|
| Docker CE from Docker's own repository. Check the key's fingerprint | Colima with the docker command line (Docker Desktop is closed) | Docker CE inside WSL2, no Docker Desktop |

Installed but not started at boot. Being in the `docker` group equals root rights: mention it.

## Apps

- **Zed** (GPL): second editor, vim mode on, telemetry off. Config in `assets/zed`.
- **Browser:** Firefox with uBlock Origin on Linux and Windows. **On macOS the user uses Safari with uBlock Origin Lite**
  from the App Store. Theme follows the system.
- **Obsidian** (closed, free) for notes and **Discord** (closed): ask.
- **Tailscale** (client open source): installed, not started. Signing in is up to the user.

## Git, GitHub, SSH

**Global identity:** name `devprjl`. The email isn't written here because this file is public: suggest the one this repository was
committed with (`git -C ~/github/respawn log -1 --format=%ae`) and let the user confirm it in the checklist.

**Work identity:** another name and email, only inside `~/Work`. Ask on every machine whether it's used for work. If not, leave this out.
Never write these values into this repository.

    git config --global includeIf."gitdir:~/Work/".path "~/.config/git/work"     # the slash after Work matters
    git config --file ~/.config/git/work user.name  "<work name>"
    git config --file ~/.config/git/work user.email "<work email>"

On Windows with WSL, set it up where the code lives. A separate work SSH key, if they want one, goes in the same file as
`core.sshCommand = ssh -i ~/.ssh/id_ed25519_work -o IdentitiesOnly=yes`. Test in a new repository in each place:
`git config user.email` must show the right one. A work commit with the personal address, or the reverse, can't be taken back after a push.

Then: `init.defaultBranch main`, `pull.rebase true`, `push.autoSetupRemote true`, delta as pager with
`syntax-theme = ansi`, editor nvim. Create a **new** ed25519 key on this machine, never copy one over; the user types the
passphrase themselves. Install `gh`; the user runs `gh auth login`, since it needs their browser. Test: `ssh -T git@github.com`.

## Local AI: only after a yes

Default is no. Ask on every machine and say what fits, using the numbers from detect:

| Memory for the model | Fits well |
|---|---|
| under 8 GB, no real GPU | recommend against it |
| 8 to 12 GB video memory, or a Mac with 16 GB | models up to about 8 GB file size |
| 16 GB video memory and more, or a Mac with 32 GB and more | larger coding models |

Ollama (MIT) plus one small coding model to start. Look up which one is good now. Linux: use `assets/systemd/ollama.service`
as a user service, never enabled at boot. On AMD measure Vulkan against ROCm: Vulkan was 30% faster on an RX 6700 XT.
Success means `ollama ps` shows 100% GPU.
