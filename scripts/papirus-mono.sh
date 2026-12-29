#!/usr/bin/env bash
# Local icon theme "Papirus-Mono": Papirus-Dark with neutral grey folders. Only links, no files copied.
set -eu
B=/usr/share/icons/Papirus; T=$HOME/.local/share/icons/Papirus-Mono
[ -d "$B/48x48/places" ] || { echo "install the Papirus icon theme first"; exit 1; }
mkdir -p "$T"
{ echo '[Icon Theme]'; echo 'Name=Papirus Mono'; echo 'Comment=Papirus Dark with neutral grey folders'
  echo 'Inherits=Papirus-Dark,hicolor'
  echo 'Directories=22x22/places,24x24/places,32x32/places,48x48/places,64x64/places'
  for s in 22 24 32 48 64; do printf '\n[%sx%s/places]\nContext=Places\nSize=%s\nType=Fixed\n' $s $s $s; done; } > "$T/index.theme"
for s in 22x22 24x24 32x32 48x48 64x64; do
  mkdir -p "$T/$s/places"
  for f in "$B/$s/places"/folder-grey*.svg; do
    [ -e "$f" ] || continue
    n=${f##*/}; ln -sf "$f" "$T/$s/places/${n/folder-grey/folder}"          # folder-grey-download.svg -> folder-download.svg
  done
  for n in inode-directory folder-projects folder-project folder-development folder-code; do
    [ -e "$T/$s/places/$n.svg" ] || ln -sf "$B/$s/places/folder-grey.svg" "$T/$s/places/$n.svg"
  done
done
echo "Papirus-Mono ready"
