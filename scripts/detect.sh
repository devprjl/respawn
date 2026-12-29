#!/usr/bin/env bash
# Read-only look at a Linux or macOS machine. Changes nothing, needs no root. Works with bash 3.2.
# Prints no names, addresses or serial numbers, so the output is safe to keep in a checklist.
export LC_ALL=C
h() { printf '\n== %s\n' "$1"; }
has() { command -v "$1" >/dev/null 2>&1; }
OS=$(uname -s)

h "system"
uname -srm
if [ "$OS" = Darwin ]; then
  sw_vers; sysctl -n machdep.cpu.brand_string
  echo "memory: $(( $(sysctl -n hw.memsize) / 1073741824 )) GB, threads: $(sysctl -n hw.ncpu)"
  csrutil status 2>/dev/null; fdesetup status 2>/dev/null
  xcode-select -p 2>/dev/null || echo "Xcode command line tools: missing"
else
  [ -r /etc/os-release ] && (. /etc/os-release; echo "distro: $PRETTY_NAME (id: $ID, like: ${ID_LIKE:-none}, version: ${VERSION_ID:-rolling}, variant: ${VARIANT_ID:-none})")
  grep -m1 'model name' /proc/cpuinfo | sed 's/.*: /cpu: /'
  awk '/MemTotal/{printf "memory: %.0f GB\n",$2/1048576}' /proc/meminfo; echo "threads: $(nproc)"
  grep -qi microsoft /proc/version && echo "inside WSL"
  [ -e /run/ostree-booted ] && echo "image-based system: packages are layered, not installed the usual way"
  if has systemd-detect-virt; then echo "virtual machine or container: $(systemd-detect-virt)"; fi
  echo "init: $(ps -p 1 -o comm= 2>/dev/null)"
  has mokutil && mokutil --sb-state 2>/dev/null
  ls /sys/class/power_supply 2>/dev/null | grep -q '^BAT' && echo "battery: yes (laptop)"
fi

h "graphics and screens"
if [ "$OS" = Darwin ]; then
  system_profiler SPDisplaysDataType 2>/dev/null | grep -E 'Chipset|Total Number of Cores|Resolution|UI Looks|Refresh'
else
  has lspci && lspci -nn | grep -E 'VGA|3D|Display' | cut -d' ' -f2-
  cat /sys/class/drm/card*/device/mem_info_vram_total 2>/dev/null | sort -un | awk '{printf "video memory (AMD): %.0f GB\n",$1/1073741824}'
  has nvidia-smi && nvidia-smi --query-gpu=name,memory.total --format=csv,noheader 2>/dev/null
  for c in /sys/class/drm/card*-*; do
    [ "$(cat "$c/status" 2>/dev/null)" = connected ] && echo "screen ${c##*/card?-}: preferred $(head -1 "$c/modes" 2>/dev/null)"
  done
  if [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ] && has hyprctl; then hyprctl monitors | grep -E '^Monitor|^\s+[0-9]+x[0-9]+@|availableModes'; fi
fi

h "disk"
df -h / "$HOME" 2>/dev/null
has findmnt && echo "root filesystem: $(findmnt -no FSTYPE /)"
has lsblk && lsblk -o NAME,SIZE,FSTYPE,MOUNTPOINTS 2>/dev/null

h "desktop"
echo "session: ${XDG_CURRENT_DESKTOP:-none} / ${XDG_SESSION_TYPE:-none}"
ls /usr/share/wayland-sessions /usr/share/xsessions 2>/dev/null
readlink /etc/systemd/system/display-manager.service 2>/dev/null
echo "login shell: $SHELL"

h "package managers"
for c in dnf apt pacman zypper apk xbps-install emerge nix rpm-ostree brew port flatpak snap mise; do has $c && printf '%s ' $c; done; echo

h "tools"
for c in nvim zsh kitty git gh eza bat batcat fd fdfind rg fzf zoxide delta lazygit lazydocker btop duf glow tree-sitter \
  node pnpm python3 rustc cargo go gcc clang cmake ninja ccache mold gdb lldb valgrind strace perf docker podman colima \
  tailscale ollama hyprctl dms fuzzel zed code obsidian firefox; do
  if has $c; then printf 'yes  %-12s %s\n' $c "$(command -v $c)"; else printf 'no   %s\n' $c; fi
done

h "existing configs"
for p in .zshrc .bashrc .gitconfig .ssh .config/nvim .config/kitty .config/hypr .config/fuzzel .config/dms .config/zed \
  .config/omniwm .config/rex .config/ghostty .config/mise .config/git .local/state/respawn; do
  [ -e "$HOME/$p" ] && echo "$p$( [ -d "$HOME/$p/.git" ] && echo ' (git repo: check for unsaved work)')"
done

h "starts by itself"
if [ "$OS" = Darwin ]; then
  ls "$HOME/Library/LaunchAgents" /Library/LaunchAgents /Library/LaunchDaemons 2>/dev/null
elif has systemctl; then
  systemctl list-unit-files --state=enabled --type=service --no-legend 2>/dev/null | awk '{print $1}' | tr '\n' ' '; echo
  systemctl --failed --no-legend 2>/dev/null
  ls "$HOME/.config/autostart" 2>/dev/null
fi

h "caches"
for p in .cache .npm .cargo/registry Library/Caches; do [ -e "$HOME/$p" ] && du -sh "$HOME/$p" 2>/dev/null; done
exit 0
