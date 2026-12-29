#!/usr/bin/env bash
# The terminal half of respawn: shell, editor, command line tools, compilers, languages, configs.
# Works on Fedora, Debian, Ubuntu, Arch (also inside WSL) and macOS. Safe to run again: a second run
# changes only what is missing. Written for bash 3.2, because that is what macOS ships.
#
#   terminal.sh plan             show what system and user would do, change nothing
#   terminal.sh system           packages; needs root on Linux (sudo, or pkexec without a terminal)
#   terminal.sh user             tools, languages, configs, Neovim plugins; never as root
#   terminal.sh check            test everything, change nothing
# Options after the word: --no-font (skip the 90 MB font), --no-lsp (skip the language servers)
set -uo pipefail
HERE=$(cd "$(dirname "$0")/.." && pwd); A=$HERE/assets
MODE=${1:-plan}; [ $# -gt 0 ] && shift
FONT=1; LSP=1
for o in "$@"; do case $o in --no-font) FONT=0;; --no-lsp) LSP=0;; *) echo "unknown option: $o"; exit 2;; esac; done
STATE=$HOME/.local/state/respawn; MANIFEST=$STATE/files; LOG=$STATE/log; CHANGES=0; FAILED=""
has() { command -v "$1" >/dev/null 2>&1; }
say() { printf '%s\n' "$*"; }
step() { printf '\n== %s\n' "$*"; }
changed() { CHANGES=$((CHANGES + 1)); say "  + $*"; }
failed() { FAILED="$FAILED\n  - $*"; say "  ! $*"; }
hash_of() { if has sha256sum; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
at_least() { [ "$(printf '%s\n%s\n' "$1" "$2" | sort -t. -k1,1n -k2,2n -k3,3n | head -1)" = "$1" ]; }   # at_least WANTED HAVE

if [ "$(uname -s)" = Darwin ]; then PM=brew
elif has dnf; then PM=dnf; elif has apt-get; then PM=apt; elif has pacman; then PM=pacman
else say "No supported package manager. Install by hand from references/tools.md."; exit 1; fi

# Packages from the system. Command line tools the distro lacks or ships too old come from mise in "user".
case $PM in
dnf) PKGS="git curl unzip tar xz which findutils procps-ng shadow-utils util-linux-user zsh zsh-autosuggestions zsh-syntax-highlighting gcc gcc-c++ clang clang-tools-extra gdb lldb make cmake ninja-build ccache mold bear cppcheck hyperfine valgrind strace ltrace nasm hexyl libasan libubsan libatomic neovim tree-sitter-cli lazygit bat eza fzf zoxide fd-find ripgrep git-delta btop duf glow ImageMagick mise";;
apt) PKGS="git curl ca-certificates gnupg unzip xz-utils procps zsh zsh-autosuggestions zsh-syntax-highlighting build-essential clang clangd clang-format clang-tidy gdb lldb cmake ninja-build ccache mold bear cppcheck valgrind strace ltrace nasm libatomic1 imagemagick mise";;
pacman) PKGS="git curl unzip which procps-ng zsh zsh-autosuggestions zsh-syntax-highlighting base-devel clang gdb lldb cmake ninja ccache mold bear cppcheck hyperfine valgrind strace ltrace nasm libatomic hexyl neovim tree-sitter-cli lazygit bat eza fzf zoxide fd ripgrep git-delta btop duf glow imagemagick mise";;
brew) PKGS="git zsh-autosuggestions zsh-syntax-highlighting cmake ninja ccache llvm bear cppcheck hyperfine nasm hexyl neovim tree-sitter-cli lazygit bat eza fzf zoxide fd ripgrep git-delta btop duf glow imagemagick mise";;
esac
missing_pkgs() {
  local p
  for p in $PKGS; do case $PM in
    dnf) rpm -q --whatprovides "$p" >/dev/null 2>&1;;
    apt) dpkg-query -W -f '${Status}' "$p" 2>/dev/null | grep -q 'ok installed';;
    pacman) pacman -Qq "$p" >/dev/null 2>&1 || pacman -Qqg "$p" >/dev/null 2>&1;;
    brew) brew list --versions "$p" >/dev/null 2>&1;;
  esac || printf '%s ' "$p"; done
}

add_mise_repo() {   # mise is packaged by Arch and Homebrew; Fedora and Debian use the project's signed repository
  case $PM in
  dnf) [ -e /etc/yum.repos.d/mise.repo ] && return 0
       curl -fsSL https://mise.jdx.dev/rpm/mise.repo -o /etc/yum.repos.d/mise.repo && grep -q '^gpgcheck=1' /etc/yum.repos.d/mise.repo && changed "mise repository";;
  apt) [ -e /etc/apt/sources.list.d/mise.list ] && return 0
       install -dm755 /etc/apt/keyrings
       curl -fsSL https://mise.jdx.dev/gpg-key.pub | gpg --batch --yes --dearmor -o /etc/apt/keyrings/mise.gpg &&
       echo "deb [signed-by=/etc/apt/keyrings/mise.gpg arch=$(dpkg --print-architecture)] https://mise.jdx.dev/deb stable main" > /etc/apt/sources.list.d/mise.list &&
       apt-get update -qq && changed "mise repository";;
  esac
}

install_packages() {
  local m keep="" p; m=$(missing_pkgs)
  [ -z "$m" ] && { say "  packages: all present"; return 0; }
  case $PM in
  dnf) dnf install --assumeno $m > /tmp/respawn-dry.$$ 2>&1
       if grep -qE '^(Removing|Downgrading)' /tmp/respawn-dry.$$; then cat /tmp/respawn-dry.$$; failed "dnf wants to remove or downgrade packages: stopped, nothing installed"; return 1; fi
       rm -f /tmp/respawn-dry.$$
       dnf -y --setopt=max_parallel_downloads=10 install $m;;
  apt) for p in $m; do if apt-cache show "$p" >/dev/null 2>&1; then keep="$keep $p"; else failed "not in this release: $p"; fi; done
       if apt-get install -s $keep | grep -q '^Remv'; then failed "apt wants to remove packages: stopped, nothing installed"; return 1; fi
       DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends $keep;;
  pacman) pacman -S --needed --noconfirm $m;;
  brew) brew install $m;;
  esac || { failed "package installation"; return 1; }
  changed "packages: $m"
}

# --- user stage ---------------------------------------------------------------
# A tool is wanted from mise only when no good version is already there.
version_of() { "$1" --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1; }
mise_wants() {
  local t c min v
  while read -r t c min; do
    if has "$c" && { [ "$min" = - ] || at_least "$min" "$(version_of "$c")"; }; then continue; fi
    printf '%s ' "$t"
  done <<L
neovim nvim 0.12
tree-sitter tree-sitter 0.25
lazygit lazygit -
lazydocker lazydocker -
eza eza -
bat bat -
fd fd -
ripgrep rg -
fzf fzf 0.48
zoxide zoxide -
delta delta -
btop btop -
duf duf -
glow glow -
hyperfine hyperfine -
hexyl hexyl -
node node 22
pnpm pnpm -
python python3 3.12
rust cargo -
go go -
L
}
mise_spec() { case $1 in node) echo node@lts;; rust) echo rust@stable;; neovim) echo aqua:neovim/neovim@latest;; *) echo "$1@latest";; esac; }

put() {   # put SOURCE DEST: copy one file, keep a backup, never overwrite the user's own later edits
  local new old rec; new=$(hash_of "$1")
  if [ -e "$2" ]; then
    old=$(hash_of "$2"); [ "$new" = "$old" ] && { record "$2" "$new"; return 0; }
    rec=$(awk -F'\t' -v f="$2" '$2==f{print $1}' "$MANIFEST" 2>/dev/null | tail -1)
    [ "${2##*/}" = lazy-lock.json ] && [ "$rec" = "$new" ] && return 0      # lazy.nvim rewrites it itself
    if [ "$rec" = "$new" ]; then say "  kept your edits: $2"; return 0; fi
    if [ -n "$rec" ] && [ "$rec" != "$old" ]; then say "  changed by you AND in respawn, kept yours: $2"; return 0; fi
    if [ "$MODE" = plan ]; then say "  would replace (after a backup): $2"; return 0; fi
    mkdir -p "$BACKUP/$(dirname "${2#$HOME/}")"; cp -pL "$2" "$BACKUP/${2#$HOME/}"
  elif [ "$MODE" = plan ]; then say "  would add: $2"; return 0; fi
  mkdir -p "$(dirname "$2")"; cp "$1" "$2"; record "$2" "$new"; changed "$2"
}
record() {
  [ "$MODE" = plan ] && return 0
  touch "$MANIFEST"; grep -qxF "$2	$1" "$MANIFEST" && return 0
  awk -F'\t' -v f="$1" '$2!=f' "$MANIFEST" > "$MANIFEST.new"; printf '%s\t%s\n' "$2" "$1" >> "$MANIFEST.new"; mv "$MANIFEST.new" "$MANIFEST"
}
put_tree() { local f; while IFS= read -r f; do put "$1/$f" "$2/$f"; done < <(cd "$1" && find . -type f ! -name .DS_Store | sed 's|^\./||' | sort); }

configs() {
  BACKUP=$STATE/backup/$(date +%Y%m%d-%H%M%S)
  put "$A/zsh/zshrc" "$HOME/.zshrc"
  put_tree "$A/nvim" "$HOME/.config/nvim"
  put_tree "$A/bat" "$HOME/.config/bat"
  put_tree "$A/btop" "$HOME/.config/btop"
  # kitty only where it is used: it has no Windows version, and WSL borrows the Windows terminal
  if has kitty || [ -d /Applications/kitty.app ]; then
    if [ $PM = brew ]; then   # on a Mac, Cmd does what Alt does elsewhere
      K=$(mktemp -d); cp -R "$A/kitty/." "$K/"
      sed -e 's/^\(map .*\)alt+/\1cmd+/' -e 's/^map ctrl+t /map cmd+t /' "$A/kitty/kitty.conf" > "$K/kitty.conf"
      put_tree "$K" "$HOME/.config/kitty"; rm -rf "$K"
    else put_tree "$A/kitty" "$HOME/.config/kitty"; fi
  fi
}

font() {
  [ $FONT = 1 ] || return 0
  if [ $PM = brew ]; then
    brew list --cask font-iosevka-nerd-font >/dev/null 2>&1 || { brew install --cask font-iosevka-nerd-font && changed "Iosevka Nerd Font"; }; return
  fi
  grep -qi microsoft /proc/version && return 0        # WSL: the font belongs in Windows
  local d=$HOME/.local/share/fonts/IosevkaNerdFontMono t
  ls "$d"/*.ttf >/dev/null 2>&1 && return 0
  t=$(mktemp -d)
  if curl -fsSL --retry 2 https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Iosevka.tar.xz -o "$t/f.tar.xz" && mkdir "$t/x" && tar -xf "$t/f.tar.xz" -C "$t/x"; then
    mkdir -p "$d"; find "$t/x" -name 'IosevkaNerdFontMono-*.ttf' -exec cp {} "$d/" \;
    has fc-cache && fc-cache -f "$d"; changed "Iosevka Nerd Font Mono"
  else failed "font download"; fi
  rm -rf "$t"
}

neovim() {
  has nvim || { failed "nvim missing"; return; }
  local data=${XDG_DATA_HOME:-$HOME/.local/share}/nvim lock now
  lock=$(hash_of "$HOME/.config/nvim/lazy-lock.json"); now=$(cat "$STATE/nvim-lock" 2>/dev/null)
  if [ "$lock" != "$now" ] || [ ! -d "$data/lazy/NvChad" ]; then
    # The first start clones the plugins and may stop on a half-built theme; the second one must be clean.
    nvim --headless "+Lazy! restore" +qa >> "$LOG" 2>&1 </dev/null
    nvim --headless "+Lazy! restore" +qa >> "$LOG" 2>&1 </dev/null && { hash_of "$HOME/.config/nvim/lazy-lock.json" > "$STATE/nvim-lock"; changed "Neovim plugins"; } || failed "Neovim plugins, see $LOG"
  fi
  [ $LSP = 1 ] || return 0
  local want="" p
  for p in lua-language-server pyright typescript-language-server rust-analyzer html-lsp css-lsp prisma-language-server stylua; do
    [ -d "$data/mason/packages/$p" ] || want="$want $p"
  done
  [ -n "$want" ] || return 0
  nvim --headless "+MasonInstall$want" +qa >> "$LOG" 2>&1 </dev/null
  for p in $want; do if [ -d "$data/mason/packages/$p" ]; then changed "language server: $p"; else failed "language server: $p"; fi; done
}

activate() {   # tools from mise, for this script only; the shell does it through .zshrc
  [ $PM = brew ] && ! has brew && [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
  export PATH="$HOME/.local/bin:$PATH"
  has mise && export PATH="${MISE_DATA_DIR:-$HOME/.local/share/mise}/shims:$HOME/.cargo/bin:$PATH"
}

check() {
  local c bad=0 t n; t=$(mktemp -d)
  ok() { if [ "$1" = 0 ]; then say "  ok    $2"; else say "  FAIL  $2"; bad=$((bad + 1)); fi; }
  step tools
  for c in zsh git nvim tree-sitter lazygit lazydocker eza bat fd rg fzf zoxide delta btop duf glow hyperfine hexyl node pnpm python3 cargo rustc go gcc g++ clang cmake ninja ccache nasm; do
    "$c" --version >/dev/null 2>&1 || "$c" version >/dev/null 2>&1; n=$?
    if [ $n = 126 ] && { [ -e /run/.containerenv ] || [ -e /.dockerenv ]; }; then say "  skip  $c (containers block it)"; else ok $n "$c"; fi
  done
  step compilers
  printf '#include <stdio.h>\nint main(void){puts("hi");}\n' > "$t/a.c"; printf '#include <print>\nint main(){std::println("hi");}\n' > "$t/a.cpp"
  printf 'fn main(){println!("hi");}\n' > "$t/a.rs"; printf 'package main\nimport "fmt"\nfunc main(){fmt.Println("hi")}\n' > "$t/a.go"
  gcc -Wall "$t/a.c" -o "$t/c" >/dev/null 2>&1 && [ "$("$t/c")" = hi ]; ok $? "C"
  clang "$t/a.c" -o "$t/cl" >/dev/null 2>&1 && [ "$("$t/cl")" = hi ]; ok $? "C with clang"
  printf '#include <iostream>\n#include <span>\nint main(){std::cout<<"hi\\n";}\n' > "$t/b.cpp"
  if g++ -std=c++23 "$t/a.cpp" -o "$t/cpp" >/dev/null 2>&1 && [ "$("$t/cpp")" = hi ]; then ok 0 "C++23"
  else g++ -std=c++20 "$t/b.cpp" -o "$t/cpp" >/dev/null 2>&1 && [ "$("$t/cpp")" = hi ]; ok $? "C++20 (this compiler is too old for all of C++23)"; fi
  gcc -g -fsanitize=address,undefined "$t/a.c" -o "$t/san" >/dev/null 2>&1 && [ "$("$t/san")" = hi ]; ok $? "memory checks (sanitizers)"
  rustc "$t/a.rs" -o "$t/rs" >/dev/null 2>&1 && [ "$("$t/rs")" = hi ]; ok $? "Rust"
  (cd "$t" && [ "$(go run a.go 2>/dev/null)" = hi ]); ok $? "Go"
  [ "$(node -p '1+1' 2>/dev/null)" = 2 ]; ok $? "Node"
  step shell and editor
  n=$(TERM=xterm-256color zsh -ic exit 2>&1 </dev/null | grep -v "can't change option: zle"); [ -z "$n" ]; ok $? "zsh starts without messages${n:+: $n}"
  zsh -ic 'whence -w ls lg lzd z _zsh_autosuggest_start' >/dev/null 2>&1 </dev/null; ok $? "aliases, zoxide and suggestions"
  n=$(cd "$t" && nvim --headless a.c "+sleep 1" "+messages" +qa 2>&1 </dev/null | grep -E 'E[0-9]+:|[Ee]rror' | head -3); has nvim && [ -z "$n" ]; ok $? "nvim starts without errors${n:+: $n}"
  nvim --headless "+lua vim.defer_fn(function() if vim.fn.maparg('jk','i')=='' or vim.fn.maparg('<leader>ff','n')=='' then vim.cmd('cq') end vim.cmd('qa') end, 800)" >/dev/null 2>&1 </dev/null; ok $? "nvim has your keys"
  rm -rf "$t"; say; [ $bad = 0 ] && say "all checks passed" || say "$bad checks failed"; return $bad
}

case $MODE in
plan) step "system ($PM)"; m=$(missing_pkgs); say "  packages to install: ${m:-none}"
  activate; step user; m=$(mise_wants); say "  from mise: ${m:-none}"; configs;;
system)
  if [ $PM != brew ] && [ "$(id -u)" != 0 ]; then say "run this part as root"; exit 1; fi
  step "packages ($PM)"
  if [ $PM = apt ]; then apt-get update -qq; has gpg && has curl || DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends curl gnupg ca-certificates; fi
  if [ $PM = pacman ] && [ -n "$(missing_pkgs)" ]; then pacman -Syu --noconfirm; fi      # Arch: never install without updating
  add_mise_repo; install_packages
  U=${TARGET_USER:-${SUDO_USER:-}}; [ -z "$U" ] && [ -n "${PKEXEC_UID:-}" ] && U=$(id -nu "$PKEXEC_UID")
  if [ $PM != brew ] && [ -n "$U" ] && [ "$(getent passwd "$U" | cut -d: -f7)" != "$(command -v zsh)" ]; then usermod -s "$(command -v zsh)" "$U" && changed "login shell: zsh"; fi;;
user)
  if [ "$(id -u)" = 0 ] && [ -z "${ALLOW_ROOT:-}" ]; then say "run this part as yourself, not as root"; exit 1; fi
  mkdir -p "$STATE"; activate
  step "tools from mise"
  if has mise; then
    for t in $(mise_wants); do
      if mise use -g -y "$(mise_spec "$t")" >> "$LOG" 2>&1; then changed "$t"; else failed "$t, see $LOG"; grep -q 'HTTP 403' "$LOG" && say "    GitHub's hourly download limit is reached: run this part again later, or after \`gh auth login\` with GITHUB_TOKEN=\$(gh auth token)"; fi
    done; mise reshim 2>/dev/null; hash -r
  else failed "mise is missing: run the system part first"; fi
  step configs; configs
  step font; font
  step "Neovim plugins and language servers"; neovim;;
check) activate; check; exit;;
*) sed -n '2,13p' "$0"; exit 2;;
esac
say; say "changes: $CHANGES"
[ -z "$FAILED" ] || { printf "failed:$FAILED\n"; exit 1; }
