# Master key table

The one source of truth for keys. When a key changes on any machine, change it here first, then in the configs, then
run `scripts/check-keys.py`. Text in code style is checked by that script; plain text is built into the system or a note.
A dash means there is no equivalent.

**The idea:** three layers that never overlap, always vim-style H J K L.
- Windows and workspaces: **Super** on Linux and Windows, **Option** on a Mac. It's the same physical spot.
- Tabs, panes and sessions inside an app: **Alt** on Linux and Windows, **Cmd** on a Mac. Again the same spot.
- Editor: Space as leader, `jk` to leave insert mode.
- In every layer: plain = go there, Shift = take it with you, Ctrl = resize.

Layers matter more than single keys. For a new window manager or terminal, translate the idea first, then the table.

## Windows and desktop

| Action | Linux | Windows | macOS |
|---|---|---|---|
| Terminal | `Super+Enter` | `Super+Enter` | - |
| Close window | `Super+Q` | `Super+Q` | `Option+C` |
| Quit the window manager | - | `Super+Shift+Q` | - |
| Focus left / down / up / right | `Super+{H,J,K,L}` | `Super+{H,J,K,L}` | `Option+{H,J,K,L}` |
| Move window | `Super+Shift+{H,J,K,L}` | `Super+Shift+{H,J,K,L}` | `Option+Shift+{H,J,K,L}` |
| Resize | `Ctrl+Super+{H,J,K,L}` | `Ctrl+Super+{H,J,K,L}` | `Ctrl+Option+{H,J,K,L}` |
| Move column | `Ctrl+Super+Shift+{H,J,K,L}` | - | `Ctrl+Option+Shift+{H,J,K,L}` |
| Previous window | `Super+Tab` `Alt+Tab` | Alt+Tab (built in) | `Option+Tab` |
| Go to workspace 1 to 10 | `Super+{1-0}` | `Super+{1-0}` | `Option+{1-0}` |
| Send window to workspace | `Super+Shift+{1-0}` | `Super+Shift+{1-0}` | `Option+Shift+{1-0}` |
| Last workspace | `Ctrl+Super+Tab` | `Ctrl+Super+Tab` | `Ctrl+Option+Tab` |
| Overview | `Super+Shift+O` | Win+Tab (built in) | `Option+Shift+O` |
| Dwindle / scrolling layout | `Super+Shift+Space` | - | `Option+Shift+Space` |
| Rotate the split | `Super+T` | `Super+T` (direction of the next split) | `Option+T` |
| Swap the split | `Super+P` | - | `Option+P` |
| Equal sizes | `Super+Shift+B` | - | `Option+Shift+B` |
| Fullscreen | `Super+Shift+F` | `Super+Shift+F` | `Option+Shift+F` |
| Stack / unstack | `Ctrl+Super+{S,U}` | - | `Ctrl+Option+{S,U}` |
| Tabbed group | `Ctrl+Super+W` | - | `Ctrl+Option+W` |
| Float / tile again | `Super+V` | `Super+V` | `Option+V` |
| Raise floating windows | `Super+Shift+R` | - | `Option+Shift+R` |
| Scratchpad / send to it | ``Super+` `` ``Super+Shift+` `` | - | ``Option+` `` ``Option+Shift+` `` |
| Move / resize with the mouse | `Super+mouse1` `Super+mouse2` | - | - |
| Workspace to monitor left / right / up / down | `Super+Shift+{A,D,W,S}` | `Super+Shift+{A,D,W,S}` | `Option+Shift+{A,D,W,S}` |
| Next / previous monitor | `Ctrl+Super+.` `Ctrl+Super+,` | - | `Ctrl+Cmd+Tab` ``Ctrl+Cmd+` `` |
| Launcher | `Alt+Space` `Super+R` `Ctrl+Super+Space` | Alt+Space (set in the launcher) | Cmd+Space (Spotlight), `Option+R` `Ctrl+Option+Space` |
| Find a file | `Super+E` | in the launcher | `Option+E` |
| File manager | `Super+Shift+E` | `Super+Shift+E` | - |
| Light / dark | `Super+Shift+T` | `Super+Shift+T` | the moon icon in the bar |
| Key guide | `Super+/` | - | - |
| Wi-Fi, Bluetooth, sound | `Super+A` | Win+A (built in) | in the bar |
| Notifications | `Super+N` | Win+N (built in) | swipe |
| Clipboard history | `Super+C` | turn on in Windows settings | - |
| Wallpaper picker | `Super+W` | - | - |
| Lock | `Super+Esc` | `Super+Esc` | Ctrl+Cmd+Q (built in) |
| Settings | `Super+,` | `Super+,` | - |
| Task manager | `Ctrl+Shift+Esc` | built in | - |
| Power menu | `Ctrl+Alt+Del` | built in | - |
| Screenshot: area / full screen | `Print` `Shift+Print` | Print (built in) | Cmd+Shift+4 / 3 (built in) |

Ask about, don't decide:
- **Close window on a Mac.** The Mac config still has Option+C, and Option+Q opens the drop-down terminal. Everywhere
  newer it's Q, by the user's own choice. Offer to make the Mac match.
- **Win+L on Windows.** Windows keeps it for locking, even from GlazeWM, and here it means "focus right". See windows.md.

## Terminal

Rex first, wherever it exists. Then the columns below apply to kitty (Linux, or macOS as a fallback) and Windows Terminal.

| Action | Linux | Windows | macOS |
|---|---|---|---|
| New tab | `Ctrl+T` | `Ctrl+T` | `Cmd+T` |
| Next / previous tab | `Ctrl+Tab` `Ctrl+Shift+Tab` | `Ctrl+Tab` `Ctrl+Shift+Tab` | `Ctrl+Tab` `Ctrl+Shift+Tab` |
| Tab 1 to 9 | `Alt+{1-9}` | `Alt+{1-9}` | `Cmd+{1-9}` |
| Split side by side / top and bottom | `Alt+D` `Alt+Shift+D` | `Alt+D` `Alt+Shift+D` | `Cmd+D` `Cmd+Shift+D` |
| Move between panes | `Alt+Shift+{H,J,K,L}` | `Alt+Shift+{H,J,K,L}` | `Cmd+Shift+{H,J,K,L}` |
| Close pane | `Alt+W` | `Alt+W` | `Cmd+W` |
| Zoom one pane | `Alt+Enter` | `Alt+Enter` | `Cmd+Enter` |
| Resize panes | `Alt+R` then H J K L, Shift = bigger, = equal, Esc leaves | `Ctrl+Alt+{H,J,K,L}` (no resize mode) | `Cmd+R` then the same |
| Pick a session | `Alt+\` | `Alt+\` (searches tabs) | `Cmd+\` |
| Next / previous session | `Alt+]` `Alt+[` | - | `Cmd+]` `Cmd+[` |
| Rename session | `Alt+Shift+R` | `Alt+Shift+R` (tab) | `Cmd+Shift+R` |

The same tab keys work in the browser and in Zed: Alt+1 to 9 (Cmd on a Mac), Ctrl+T, Ctrl+Tab.

## Neovim

The most important layer: the user lives here. Same config on every system, in `assets/nvim`, so nothing needs translating.
LazyVim-style keys on NvChad. NvChad's own mappings are deliberately not loaded. Everything is in `lua/mappings.lua`; these
are the ones used all day. Mode `n` normal, `i` insert, `x` selection, `lsp` = only in files with a language server.

| Keys | Mode | Action |
|---|---|---|
| `jk` | i | Leave insert mode |
| `<C-s>` | n | Save |
| `<C-h>` `<C-k>` `<C-l>` | n | Move between splits (down is `<C-w>j`, except on a Mac) |
| `<leader>-` `<leader>\|` | n | Split below / right |
| `<leader>wd` `<leader>wr` | n | Close split / resize mode with H J K L |
| `<S-h>` `<S-l>` | n | Previous / next buffer |
| `<leader>bb` `<leader>bd` `<leader>bo` | n | Other buffer / close buffer / close the others |
| `<A-j>` `<A-k>` | n | Move line down / up |
| `<leader><space>` `<leader>ff` `<leader>fr` `<leader>fg` | n | Find files / files / recent / git files |
| `<leader>/` `<leader>sg` `<leader>sw` | n | Search text / text / this word |
| `<leader>,` `<leader>e` `<leader>E` | n | Switch buffer / file tree / file tree at this file |
| `s` `S` | n | Jump with flash |
| `<leader>gg` `<leader>gs` `<leader>gb` | n | lazygit / git status / blame line |
| `]h` `[h` `<leader>ghs` `<leader>ghr` `<leader>ghp` | n | Next / previous change, stage, undo, preview |
| `]d` `[d` `<leader>cd` `<leader>xx` `<leader>xX` | n | Next / previous problem, show it, list for the file / for all |
| `<leader>cf` `<leader>cm` `<leader>l` | n | Format / Mason / Lazy |
| `<leader>ft` `<leader>fT` | n | Terminal below / floating |
| `<leader><tab><tab>` `<leader><tab>]` `<leader><tab>d` | n | New / next / close tab page |
| `<leader>uw` `<leader>ul` `<leader>ud` `<leader>uC` `<leader>ub` | n | Toggle wrap / numbers / problems, pick theme, light/dark |
| `<leader>qq` | n | Quit all |
| `gd` `gr` `gI` `K` `<leader>ca` `<leader>cr` | lsp | Definition / uses / implementation / docs / fix / rename |

Two keys differ per system:
- **Terminal:** Ctrl+J, but Cmd+J on a Mac.
- **Move line (Alt+J / Alt+K)** can't work on a Mac while OmniWM owns Option. Use Ctrl+Shift+J / K there and mention it in the checklist.

Never load NvChad's default mappings, never swap the config for LazyVim or another distribution, and never "tidy"
`mappings.lua`. A changed editor key costs this user more than any other change.
