#!/usr/bin/env bash
# install.sh — set up `grab`: install yt-dlp + ffmpeg if missing, then put
# `grab` on your PATH (~/.local/bin). Safe to re-run (idempotent).
#
#   ./install.sh            install + link
#   ./install.sh --check    show what would happen, change nothing
#
# https://github.com/CastilloworksAi/grab   (MIT)
set -euo pipefail

DRYRUN=0
[[ "${1:-}" == "--check" || "${1:-}" == "--dry-run" ]] && DRYRUN=1

c_reset=$'\033[0m'; c_grn=$'\033[32m'; c_dim=$'\033[2m'
ok()  { printf '%s✓%s %s\n' "$c_grn" "$c_reset" "$*"; }
run() { if [[ $DRYRUN -eq 1 ]]; then printf '%swould run:%s %s\n' "$c_dim" "$c_reset" "$*"; else eval "$*"; fi; }
have(){ command -v "$1" >/dev/null 2>&1; }

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BINDIR="${HOME}/.local/bin"

install_pkg() {
  local pkg="$1"
  if have apt-get;   then run "sudo apt-get install -y $pkg"
  elif have brew;    then run "brew install $pkg"
  elif have dnf;     then run "sudo dnf install -y $pkg"
  elif have pacman;  then run "sudo pacman -S --noconfirm $pkg"
  else echo "No supported package manager found; install '$pkg' manually." >&2; return 1; fi
}

# yt-dlp: prefer pip (newest), fall back to package manager
if have yt-dlp; then ok "yt-dlp already installed"
else
  if have pipx;     then run "pipx install yt-dlp"
  elif have pip3;   then run "pip3 install --user --upgrade yt-dlp"
  else install_pkg yt-dlp; fi
fi

# ffmpeg
if have ffmpeg; then ok "ffmpeg already installed"; else install_pkg ffmpeg; fi

# link grab onto PATH
run "mkdir -p '$BINDIR'"
run "ln -sf '$SCRIPT_DIR/grab' '$BINDIR/grab'"
run "chmod +x '$SCRIPT_DIR/grab'"
ok "linked grab -> $BINDIR/grab"

case ":$PATH:" in
  *":$BINDIR:"*) ok "$BINDIR is on your PATH" ;;
  *)
    # shellcheck disable=SC2016  # the literal $PATH is intentional in this hint
    printf '\nAdd this to your shell rc:\n  export PATH="%s:$PATH"\n' "$BINDIR" ;;
esac

if [[ $DRYRUN -eq 0 ]]; then
  printf '\nTry it:  %sgrab --check%s\n' "$c_dim" "$c_reset"
fi
