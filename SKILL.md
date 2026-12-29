---
name: respawn
description: Rebuild the user's complete development environment on any machine - Linux (any distro), macOS or Windows - with their tiling window manager, terminal, Neovim, shell, CLI tools, compilers, theme and the same keybinds everywhere. Use this whenever the user mentions a new, fresh or reinstalled computer, a new distro, "set up my machine / laptop / PC / Mac / Windows / WSL", "my dev environment", "my dotfiles", "my rice", "make this feel like my other machine", debloating before setup, or repairing or re-checking a setup made earlier - even if they don't say "respawn". Also use it when they want their Neovim, kitty, Hyprland, OmniWM, GlazeWM, Rex or zsh config or keybinds on another machine. Not for setting up a single project's dependencies or a server for deployment.
---

# Respawn

New machine, same user. At the end the user opens the lid and starts coding, with every key where their fingers expect it.

They built this setup over many hours and corrected a lot of details. Those corrections are the valuable part, so before
you decide anything, read `references/profile.md` (who they are, what they like, what they rejected) and
`references/lessons.md` (what already went wrong once). Then read the one file for this system: `references/linux.md`,
`macos.md` or `windows.md`. Open `keybinds.md`, `look.md` and `tools.md` when you reach those steps.

The bundled configs in `assets/` are the user's real ones. Deploy them rather than writing new ones. When something doesn't
fit this machine, adapt the smallest possible part.

## The run

Keep a progress file at `~/.local/state/respawn/progress.md`: the approved checklist, what's done, what's next. Setups need
restarts and logouts, and the next session starts from that file. If it exists already, continue from it. If the setup is
finished, this is a repair run: check everything and change only what's missing or broken.

**1. Look.** Run `scripts/detect.sh` (Linux, macOS, inside WSL) or `scripts/detect.ps1` (Windows). It changes nothing.
Read its output for what matters: is this machine fresh or in use, what's already good, how strong is it, laptop or desktop.

**2. Research.** The choices in `tools.md` were right on the date written there. For each big part (window manager, bar,
launcher, terminal, login screen) check on the web, today and for this system: still maintained (release or commits in the
last months), open source, available here through a trusted source, compatible with this version. Keep the choice if it
passes, since familiar beats new. If it fails, or something is clearly better, propose the change with one line of reason.
Prefer in this order: the system's own packages, the project's official repository, Flatpak or Homebrew, mise. Avoid
`curl | sh` installers and random community repositories.

**3. One checklist.** Show a single list and get one approval. This is the user's chosen way of working: they approve once,
then walk away. Use this layout and leave out empty parts:

    # Respawn plan for <system, CPU, GPU, memory>
    ## Install          (grouped by purpose; mark each closed-source item)
    ## Change           (settings, login shell, default apps, services turned off at startup)
    ## Remove           (item, size, why; nothing here happens without a yes)
    ## Different from your usual setup   (what this system can't do, and the closest match)
    ## Questions        (each with your recommendation)

Always ask here, because the answer differs per machine:
- **Local AI?** Off unless they say yes. They expect to want it only on their powerful PC. Say what this machine could run
  (see `tools.md`), so it's an easy decision.
- **Work on this machine too?** Globally the user is `devprjl` with their personal email. Work has another name and email that must
  only apply inside `~/Work`. If yes, ask for both. Details under "Git" in `tools.md`.
- **Windows only:** native desktop plus WSL2, or Windows only? Recommend the first; `windows.md` has the reasons.
- Closed-source apps (Discord, Obsidian and so on) together in one question. Rex and Claude Code are already decided.
- Anything you're really unsure about, and whose files these are if the machine belonged to someone else.

Keep it to about six questions, in one round, with the question tool if there is one. A small choice with a sensible default isn't
a question: write it under "Change" with your default, and the user can strike it out. Ten questions feel like the hassle
this skill is supposed to remove.

**4. Safety net.** Before the first change: a snapshot (btrfs, Timeshift, APFS local snapshot) or a Windows restore point if
the system offers one, and copies of every config you'll touch in `~/.local/state/respawn/backup/`. `terminal.sh` makes
its own copies.

**5. Clean up.** See "Cleaning" below.

**6. Terminal, tools, languages.** `scripts/terminal.sh` does this whole part on Fedora, Debian, Ubuntu, Arch, WSL and macOS:

    bash scripts/terminal.sh plan      # what would happen, changes nothing
    bash scripts/terminal.sh system    # as root on Linux: sudo, or pkexec when there's no terminal to type a password in
    bash scripts/terminal.sh user      # as the user
    bash scripts/terminal.sh check     # test all of it

On another distro, use its package list as the guide. Extra tools by purpose are in `tools.md`.

**7. Desktop and look.** Follow the system file, with colors, font, wallpapers and timing from `look.md`. The bundled desktop
configs contain `@HOME@` where a full path is needed: replace it.

**8. Keys.** `references/keybinds.md` is the master table. Then run `python3 scripts/check-keys.py <linux|windows|macos> --home ~`.
On Linux and in WSL it also starts Neovim and checks the editor keys there.

**9. Test everything.** `terminal.sh check`, the key check, no failed services, no config errors, correct resolution and
refresh rate, light/dark switching in every open app, copy and paste, sound, screenshots. Take a screenshot and look at it
yourself: the user judges this by eye. Fix what fails, then test again. Report honestly what you couldn't test.

**10. Hand over.** Write a short guide with this machine's real keys and update command to `~/.local/share/respawn/guide.md`
(Super+/ opens it on Linux). Finish with what only the user can check, such as unlocking the screen, a Bluetooth device
or signing in to apps. If this run taught you something new, add it to `references/lessons.md` and offer to push it.

## Stop and ask

The checklist approval covers what's written in it. Outside of it, stop and ask before you:
- delete or overwrite anything the user made, or anything you can't identify
- install something closed source or from an unknown publisher
- touch partitions, bootloaders, encryption, Secure Boot or firmware
- replace the login screen, or remove a desktop. Do that only after they've logged in to the new one and said it works
- turn off a security feature

When a question comes up in the middle, keep working on parts that don't depend on it.

## Cleaning

The user wants no junk, but they'd rather keep something useless than lose something that matters.

- **Windows:** the thorough one. List preinstalled apps, ads, telemetry and startup programs in the checklist, remove what's
  approved. `windows.md` says what has to stay.
- **macOS and Linux:** leave system apps alone. Offer unused packages, old caches and unneeded startup items.
- **Large files:** list the biggest with sizes and let the user choose. Never decide from the name.
- **Closed-source apps:** point them out with an open alternative. "As few as possible" is the wish, not "none".
- Before removing packages, do a dry run and read the complete list. Stop if it takes along anything that isn't yours to remove.

## Ways of working

- Dry run first, then the real command, then a check that it worked.
- One root script per phase instead of many password prompts. Show what it does.
- Slow, independent jobs run at the same time, but never two package manager runs at once.
- Nothing extra starts at boot. Docker, databases, Tailscale and local AI are installed but started by hand.
- Files the user has edited themselves win over the bundled ones. `terminal.sh` keeps them and says so; do the same by hand.
- This repository is public. Never write names, email addresses, network names, serial numbers, keys or tokens into it, not
  even in `lessons.md`.
