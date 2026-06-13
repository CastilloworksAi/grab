# grab 🎣

[![ci](https://github.com/CastilloworksAi/grab/actions/workflows/ci.yml/badge.svg)](https://github.com/CastilloworksAi/grab/actions/workflows/ci.yml)
[![license: MIT](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

**Download any video or audio off the internet with one short word.**

It feels illegal. It's just a folder. `grab` is a friendly wrapper around the
battle-tested [`yt-dlp`](https://github.com/yt-dlp/yt-dlp) + `ffmpeg`, with no
flags to memorize.

```bash
grab https://www.youtube.com/watch?v=...      # best-quality video, here
grab audio https://soundcloud.com/...          # just the audio, as .mp3
grab https://vimeo.com/... --to ~/Videos        # choose where it lands
grab list https://www.youtube.com/watch?v=...   # see formats, download nothing
```

That's the whole tool. It works on **1000+ sites** (anything yt-dlp supports —
YouTube, Vimeo, SoundCloud, Twitter/X, TikTok, Reddit, and on and on).

---

## Quick start

```bash
git clone https://github.com/CastilloworksAi/grab.git
cd grab
./install.sh        # installs yt-dlp + ffmpeg if missing, puts `grab` on PATH
grab --check        # confirm you're good
```

The installer is **idempotent** — safe to re-run. It uses `pipx`/`pip` for
yt-dlp (so you get the newest version) and your system package manager for
ffmpeg. Supports apt, brew, dnf, and pacman.

## Usage

| Command | What it does |
|---|---|
| `grab <url>` | Best video+audio, merged to `.mp4`, into the current folder |
| `grab audio <url>` | Audio only, converted to a high-quality `.mp3` |
| `grab <url> --to <dir>` | Save into `<dir>` instead of here |
| `grab list <url>` | Print available formats; download nothing |
| `grab --check` | Verify `yt-dlp` + `ffmpeg` are installed |
| `grab --print-cmd <url>` | Print the exact `yt-dlp` command (debug / learn) |
| `grab --help` / `--version` | The basics |

### Examples

```bash
# Grab a talk to watch on the plane
grab https://www.youtube.com/watch?v=dQw4w9WgXcQ

# Rip a podcast episode to mp3 for the gym
grab audio https://example.com/podcast/ep-42

# Drop a download straight into your editing folder
grab https://vimeo.com/12345 --to ~/Projects/edit/footage
```

## How it works

`grab` doesn't reinvent anything — it just gives `yt-dlp` sane defaults so you
never have to look up flags again:

- **Video:** `-f bv*+ba/b` (best video + best audio, fall back to best single
  file), merged to `.mp4`.
- **Audio:** `-x --audio-format mp3 --audio-quality 0` (highest quality).
- Sensible everywhere: `--no-playlist`, `--restrict-filenames`, clean output
  templates, live progress.

Curious what it'll run? `grab --print-cmd <url>` prints the command without
executing it.

## Is this legal?

Downloading content you don't have rights to may violate a site's terms of
service or copyright law where you live. Use `grab` for things you're allowed
to download — your own uploads, Creative Commons media, content with an explicit
download option, public-domain works. **You're responsible for what you grab.**

## Troubleshooting

- **`yt-dlp missing`** → run `./install.sh`, or `pipx install yt-dlp`.
- **Audio/merge fails** → install `ffmpeg` (`grab --check` will tell you).
- **A site stopped working** → update yt-dlp: `pipx upgrade yt-dlp` (sites
  change; yt-dlp ships fixes constantly).

## Development

```bash
bash tests/test.sh   # full suite — no network, no GPU, no yt-dlp required
```

The suite mocks yt-dlp/ffmpeg and asserts on the command `grab` *would* run, so
it's fast and deterministic. CI also runs `shellcheck`.

## License

MIT — see [LICENSE](LICENSE).
