# Linux

Works from this reference build: Fedora 45, Hyprland 0.57 with Lua config, DMS 2.2, kitty, greetd. Everything in `assets/` is
tested there. On other distros the parts are the same and only the source of the packages changes.

## Is this the right desktop for this machine?

| Situation | Do this |
|---|---|
| Recent Fedora, Arch, openSUSE Tumbleweed, NixOS and similar | Hyprland + DMS |
| Debian stable, Ubuntu LTS and similar | Hyprland is often missing or too old for the Lua config. Check the version. Offer: a tiler the distro does package (niri, Sway) with keys translated from the table, or a distro switch. Never mix in packages from testing |
| NVIDIA | Works, but read Hyprland's current NVIDIA page first |
| Image-based (Silverblue and similar) | Layer the desktop, put tools in mise or a toolbox. Tell the user it's a different way of working |
| Server or no screen | Terminal part only |

## Packages

Fedora sources that worked. Limit each extra repository to its own packages with `includepkgs`, so it can never replace system parts:
- Hyprland: Copr `lionheartp/Hyprland`, `includepkgs=hypr*,aquamarine*,xdg-desktop-portal-hyprland*`
- DMS: Coprs `duxlabs/dms` (`dms*`) and `duxlabs/dux-repo` (`dux-qt-runtime,dux-greeter,dux-search,dux-gop,cpptrace*,matugen`)
- Docker CE and mise: their own repositories. Full video codecs: RPM Fusion free (`ffmpeg`, `mesa-va-drivers-freeworld` on AMD)

Desktop: hyprland, xdg-desktop-portal-hyprland, hyprland-guiutils, dms, matugen, fuzzel, greetd, dux-greeter, grim, slurp,
swappy, kitty, nautilus, papers, loupe, mpv, gnome-keyring (with its PAM part), adw-gtk3-theme, papirus-icon-theme, libnotify,
wl-clipboard, playerctl. On Arch most of these are in the official repositories; look at an AUR package before building it.

## Order

1. Keep the old desktop and its login screen for now. Install the new one next to it.
2. Copy `assets/hypr`, `fuzzel`, `dms`, `zed` to `~/.config/`. Replace `@HOME@` in `dms/settings.json`. `chmod +x` the scripts in `hypr/scripts`.
3. Add one exact monitor line per screen to `hyprland.lua` (`hyprctl monitors` lists the modes): highest resolution, then highest
   refresh rate. Set scale so text is readable on a laptop.
4. Icons (`scripts/papirus-mono.sh`), gsettings: `color-scheme`, `gtk-theme`, `icon-theme`, `monospace-font-name`, `cursor-theme`.
   Then DMS's one-time GTK setup, or GTK apps stay dark in light mode.
5. Wallpapers (see look.md), one per mode, through `dms ipc`.
6. `systemctl --user enable dms`.
7. Test it nested in a window first: `Hyprland --verify-config`, then a nested session. Then ask the user to log in to it.
8. Login screen: greetd with `dms-greeter --command hyprland`. Add `OnFailure=getty@tty1.service`, so a broken greeter still leaves a text
   login. Copy the monitor lines there too. Automatic login is off in the bundled settings: ask.
9. The old desktop goes only after the user has logged in to the new one after a restart and agreed. Take a snapshot. Do a dry run,
   read the whole list, and mark shared packages as wanted first. Fedora also needs its identity package swapped
   (`fedora-release-kde-desktop` to `fedora-release`).

## Settings

- Services off at boot: docker, containerd, tailscaled, ModemManager (no mobile modem), NetworkManager-wait-online. Look before switching off.
- Desktop PC: performance power profile. Laptop: ask.
- Home folders: `enabled=False` in `~/.config/user-dirs.conf`, point the unused ones at `$HOME/`, and remove the empty folders. Never one with files in it.
- Dual boot with Windows: menu always visible, Linux first. **BitLocker:** starting Windows through GRUB can trigger the recovery key
  question. The user has to save the key or turn it off before you change anything. Secure Boot can stay on.

## Tests

`hyprctl configerrors` is empty, `systemctl --failed` and `systemctl --user --failed` are empty, `vainfo` lists H264 and HEVC, the refresh rate is
right in `hyprctl monitors`, and every key in the table does its job.
