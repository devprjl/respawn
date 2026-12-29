# Look

## Colors

| | Dark | Light |
|---|---|---|
| Background | `#0a0a0b` | `#f7f7f5` |
| Raised surfaces | `#121214` `#161619` `#1e1e22` `#28282d` | `#f6f6f4` `#f0f0ee` `#e8e8e6` `#dededb` |
| Text | `#ededef` | `#1a1a1c` |
| Accent | `#e5484d` | `#c62a2f` |
| Outline | `#3a3a40` | `#c2c2bf` |
| Selection | `#4a1518` | `#f6c9ca` |

Terminal colors 0 to 15 are in `assets/kitty/dark-theme.auto.conf` and `light-theme.auto.conf`. Convert those for other
terminals and don't let a tool generate them: generated ones were unreadable. The light set passes for text on paper white.

Ready to use: kitty, Windows Terminal (`assets/windows/terminal.json`), the desktop shell (`assets/dms/themes/fsociety.json`),
Zed (`assets/zed`, themes named "DankShell Dark/Light"), launcher (`assets/fuzzel`). Neovim uses base46 `yoru` and
`one_light` and follows the terminal's background by itself. bat, delta and btop use the terminal's colors.
Claude Code: theme `auto`. Set apps such as Obsidian, Discord and the browser to "follow system".

## Shape

Gaps 10 between windows, 5 to the screen edge, 8 at the bottom. Border 2, active border in the accent color. Corners 8.
No shadows. Blur only behind menus. Windows stay opaque. Animations 0.15 s, quick start and soft end
(`cubic-bezier(0.2, 0.9, 0.2, 1)`); windows grow from 92%, workspaces slide 8% with a fade.

## Font and icons

Iosevka Nerd Font Mono: terminal 13, Zed 15, bar and launcher 13. Icons on Linux: `scripts/papirus-mono.sh` builds
Papirus-Mono (dark, grey folders) from the Papirus package; Papirus-Light in light mode. Apps: adw-gtk3. Cursor: Adwaita 24.

## Wallpapers

Not stored here, because they're other people's work. Download from wallhaven by its id; the API gives the file link:
`https://wallhaven.cc/api/v1/w/<id>`, field `data.path`.

| Use | Id | Save as |
|---|---|---|
| Light mode | `yqe81l` | `manga-city.jpg` |
| Dark mode | `2y7owx` | `torii-dark.png` |
| Lock screen | `3lwq86` | `dragon.jpg` |

Put them in `~/.local/share/wallpapers`. The wallpaper changes together with light/dark. On the lock screen the dragon stays
uncovered: clock at the top left, password box below the dragon. If an id is gone, show the user a few real alternatives.

## Light/dark, instantly

What "good" looks like, measured on the Linux PC: terminal under 0.1 s, Neovim under 0.2 s, no flash. The trick is the order:
change the system's own light/dark setting first, since apps listen to that, and let theme generators run afterwards. A frozen
picture of the screen fades out over the change (`assets/dms/plugins/themeButton`). Test with everything open at once.
