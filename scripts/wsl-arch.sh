#!/usr/bin/env bash
# First steps inside a fresh Arch on WSL, as root: user, wsl.conf, packages, yay, Docker. Safe to run again.
#   wsl -d <name> -u root -- bash /mnt/c/<path to respawn>/scripts/wsl-arch.sh <user> <hostname>
# Then `wsl --terminate <name>` and run terminal.sh user as the user.
set -euo pipefail
[ $# = 2 ] && [ "$(id -u)" = 0 ] || { sed -n '2,4p' "$0"; exit 2; }
U=$1; HOST=$2
REPO=$(cd "$(dirname "$0")/.." && pwd)

echo '== pacman'
[ -s /etc/pacman.d/gnupg/pubring.gpg ] || { pacman-key --init; pacman-key --populate archlinux; }
sed -i -e 's/^#Color/Color/' -e 's/^#\?ParallelDownloads.*/ParallelDownloads = 10/' /etc/pacman.conf
pacman -Syu --noconfirm
pacman -S --needed --noconfirm base-devel git sudo openssh github-cli wl-clipboard man-db man-pages less docker docker-compose docker-buildx

echo '== locale'
sed -i 's/^#en_US.UTF-8 UTF-8/en_US.UTF-8 UTF-8/' /etc/locale.gen
locale-gen
echo 'LANG=en_US.UTF-8' > /etc/locale.conf

echo '== user'
id "$U" >/dev/null 2>&1 || useradd -m -G wheel "$U"
usermod -aG wheel,docker "$U"
# "wsl -u root" gives root without a password anyway, so a sudo password would protect nothing here
echo '%wheel ALL=(ALL:ALL) NOPASSWD: ALL' > /etc/sudoers.d/10-wheel
chmod 440 /etc/sudoers.d/10-wheel
visudo -cf /etc/sudoers.d/10-wheel

echo '== wsl.conf'
[ -e /etc/wsl.conf ] && [ ! -e /etc/wsl.conf.respawn-backup ] && cp /etc/wsl.conf /etc/wsl.conf.respawn-backup
cat > /etc/wsl.conf <<EOF
[boot]
systemd=true

[network]
hostname=$HOST

[user]
default=$U

[interop]
enabled=true
# Windows folders in PATH make every command lookup in zsh slow
appendWindowsPath=false
EOF

echo '== docker: installed, started by hand'
systemctl disable docker.service docker.socket 2>/dev/null || true

echo '== respawn packages'
TARGET_USER=$U bash "$REPO/scripts/terminal.sh" system

echo '== yay'
if ! command -v yay >/dev/null; then
  d=$(sudo -u "$U" mktemp -d)
  sudo -u "$U" git clone --depth 1 https://aur.archlinux.org/yay.git "$d/yay"
  (cd "$d/yay" && sudo -u "$U" makepkg -sri --noconfirm)
  rm -rf "$d"
fi
sudo -u "$U" yay --version
echo 'ROOT PART DONE'
