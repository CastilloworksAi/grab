#!/usr/bin/env bash
# Dependency-light test runner for grab. No bats, no network, no yt-dlp needed:
# it mocks yt-dlp/ffmpeg and asserts on the command grab *would* run.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GRAB="$ROOT/grab"
pass=0; fail=0
c_grn=$'\033[32m'; c_red=$'\033[31m'; c_reset=$'\033[0m'

ok()   { printf '%s✓%s %s\n' "$c_grn" "$c_reset" "$1"; pass=$((pass+1)); }
bad()  { printf '%s✗%s %s\n' "$c_red" "$c_reset" "$1"; fail=$((fail+1)); }

# assert <name> <expected-substr> <actual>
contains() { case "$3" in *"$2"*) ok "$1";; *) bad "$1 (missing '$2' in: $3)";; esac; }
# run grab and capture stdout (errors silenced)
g() { "$GRAB" "$@" 2>/dev/null; }

echo "== syntax =="
for f in "$ROOT/grab" "$ROOT/install.sh" "$ROOT/tests/test.sh"; do
  if bash -n "$f"; then ok "bash -n $(basename "$f")"; else bad "bash -n $(basename "$f")"; fi
done

echo "== cli basics =="
contains "version"        "1.0.0"      "$(g --version)"
contains "help shows url" "grab <url>" "$(g --help)"

echo "== command building (dry-run, no download) =="
out="$(g --print-cmd 'https://x.test/v')"
contains "video: best format"   "bv"                 "$out"
contains "video: mp4 merge"     "merge-output-format" "$out"
contains "video: output tmpl"   "title"              "$out"
contains "video: url present"   "x.test/v"           "$out"

out="$(g audio 'https://x.test/song' --print-cmd)"
contains "audio: extract"       "audio-format"       "$out"
contains "audio: mp3"           "mp3"                "$out"

out="$(g list --print-cmd 'https://x.test/v')"
contains "list: formats flag"   "F"                  "$out"

out="$(g --print-cmd 'https://x.test/v' --to /tmp/vids)"
contains "dest: honors --to"    "/tmp/vids"          "$out"

echo "== error handling =="
if g --print-cmd >/dev/null 2>&1; then bad "missing url should fail"; else ok "missing url exits nonzero"; fi
if g --bogus 'u' >/dev/null 2>&1; then bad "unknown flag should fail"; else ok "unknown flag exits nonzero"; fi

echo "== --check with mocked deps =="
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
printf '#!/bin/sh\necho 2099.01.01\n' > "$tmp/yt-dlp"; chmod +x "$tmp/yt-dlp"
printf '#!/bin/sh\nexit 0\n'          > "$tmp/ffmpeg"; chmod +x "$tmp/ffmpeg"
if PATH="$tmp:$PATH" GRAB_YTDLP="yt-dlp" "$GRAB" --check >/dev/null 2>&1; then
  ok "--check passes when deps present"
else bad "--check should pass when deps present"; fi

echo "== installer dry-run is side-effect free =="
if "$ROOT/install.sh" --check >/dev/null 2>&1; then ok "install.sh --check runs clean"; else bad "install.sh --check failed"; fi

echo
printf 'passed %d, failed %d\n' "$pass" "$fail"
[[ $fail -eq 0 ]]
