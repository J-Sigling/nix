# 7. REAPER and Neural DSP

This guide covers the music-production setup: native REAPER on Linux plus the
Windows Neural DSP VST3 plugins, bridged by yabridge. It also explains what
belongs in a song repository and what must stay machine-local.

## What the main configuration installs

| Package | Why |
|---|---|
| `reaper` | The DAW (7.55 on the pinned nixpkgs) |
| `yabridge` / `yabridgectl` | Runs Windows VST2/VST3 plugins as if they were native |
| `wineWowPackages.yabridge` | Wine **9.21 Staging**, the exact build yabridge 5.1.1 is compiled against |
| `wine-neuraldsp` | Small local helper that always uses `~/.wine-neuraldsp` |

`wineWowPackages.yabridge` is not a typo. yabridge 5.1.1 does **not** work with
Wine 9.22 or 10.x, so the normal `wine` (10.0) and
`wineWow64Packages.staging` (10.20) packages are the wrong choice. Use the
`wineWowPackages.yabridge` variant, not `wineWow64Packages.yabridge`: the
latter is a second, differently-built Wine and would add another ~3 GB to the
store. nixpkgs' yabridge already depends on the `wineWowPackages` build, so
putting it on `PATH` costs no extra disk; it just gives you a `wine` command
for installers.

The system side lives in `modules/nixos/audio.nix`: PipeWire's JACK server and
realtime scheduling limits for the `realtime` group. Both are needed for
low-latency work; without the limits yabridge warns about `RLIMIT_RTTIME` and
plugins can xrun under load.

Nothing about the plugins themselves is declarative. Neural DSP ships a
proprietary Windows installer and uses iLok/PACE activation, so the plugins,
the Wine prefix and the licence state stay outside Nix and outside Git.

## One-time setup

### 1. REAPER licence

REAPER is unfree but the licence is a normal file, not an iLok licence. Copy it
into REAPER's resource directory:

```bash
mkdir -p ~/.config/REAPER
cp /path/to/reaper-license.rk ~/.config/REAPER/
```

Do not put this file in the Nix store (it is world-readable) or in a song repo.

### 2. Create the Wine prefix

Use the helper so the prefix path is always the same:

```bash
wine-neuraldsp wineboot -u
wine-neuraldsp winecfg      # set the reported Windows version to Windows 10
```

The prefix is the emulated machine. Back it up, and do not delete it casually:
iLok machine activations are tied to it, and recreating it can consume another
activation slot.

### 3. iLok License Manager

Neural DSP licences are iLok licences. Install the **Windows** iLok License
Manager into the same prefix:

```bash
# Optional but helps the iLok UI render correctly.
WINEPREFIX="$HOME/.wine-neuraldsp" \
  nix shell nixpkgs#winetricks -c winetricks corefonts

wine-neuraldsp ~/Downloads/iLokLicenseManagerInstaller.exe
```

Then open iLok License Manager, sign in, and activate the Neural DSP licence to
**this computer** (machine activation) or to **iLok Cloud**.

Caveats:

- iLok USB dongles are not visible under Wine. Neural DSP permits computer
  activation, so a dongle is not required — but a dongle-only licence will not
  work here.
- If iLok License Manager will not start under 9.21, the fallback is to run it
  once under `wineWow64Packages.staging` (10.20) **in the same prefix**,
  activate, and then go back to 9.21 for the plugins.
- If a plugin later reports “no licence” while iLok shows one, start iLok
  License Manager once and leave it open, or run
  `WINEPREFIX="$HOME/.wine-neuraldsp" wineserver -k` and reopen REAPER.

### 4. Install the Neural DSP plugins

```bash
wine-neuraldsp ~/Downloads/Archetype-*.exe
```

The VST3s land in `C:\Program Files\Common Files\VST3` inside the prefix. If an
installer also writes VST2s, they usually go to
`C:\Program Files\Steinberg\VstPlugins`.

A 14-day trial is the cheapest way to validate the whole chain before
activating a paid licence.

### 5. Bridge the plugins into Linux

```bash
yabridgectl add "$HOME/.wine-neuraldsp/drive_c/Program Files/Common Files/VST3"
yabridgectl sync
yabridgectl status
```

`sync` creates the native wrappers under `~/.vst3/yabridge`. Re-run it whenever
you install or remove a plugin; do not move plugin directories afterwards.

### 6. REAPER

Open **Options → Preferences → Plug-ins → VST**, add or confirm `~/.vst3`, and
re-scan. The Neural DSP plugins then appear in REAPER's FX browser.

## Daily use

```bash
reaper
```

No shell or flake is needed. The bridged plugin starts `yabridge-host.exe`
under Wine 9.21, using the prefix recorded in the wrapper.

Useful checks:

```bash
yabridgectl status          # wrappers and Wine version
WINEPREFIX="$HOME/.wine-neuraldsp" wineserver -k   # kill leftover Wine processes if a plugin hangs
```

## Song repositories

Each song is a small Git repo created from the template:

```bash
mkdir my-song && cd my-song
nix flake init -t /path/to/nix#reaper
git init
```

The template contains:

- `flake.nix` — optionally pins REAPER for this song; it does **not** carry
  yabridge or Wine.
- `.gitignore` — ignores `media/`, `renders/`, peaks, backups and audio files.
- `.gitattributes` — normalises REAPER's text files to LF and has commented-out
  Git LFS rules for later.
- `README.md` — session notes and plugin list.
- `media/.gitkeep`, `renders/.gitkeep` — keep the empty folders in Git.

Commit the `.RPP`, track templates, FX chains and notes. Audio is ignored for
now, so back up `media/` separately; if a song later needs its audio in the
repo, enable Git LFS and uncomment the rules in `.gitattributes`.

Keep a plugin list in the song README (names and versions). A project made with
the Windows VST3 usually resolves to the yabridge wrapper on Linux, but
recording the versions makes future troubleshooting much easier.

## Where state lives

| Path | Contents | Backed up? |
|---|---|---|
| Nix repo | packages, Wine pin, yabridge config | Git |
| `~/.config/REAPER/` | `reaper.ini`, licence, settings | Licence + settings manually |
| `~/.wine-neuraldsp/` | iLok/PACE, plugins, activation data | Yes, keep a copy |
| `~/.vst3/yabridge/` | generated wrappers | Regenerated by `yabridgectl sync` |
| Song repo | `.RPP`, notes, templates | Git |
| Song `media/` | recorded audio | Separate backup |

## Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| Plugin missing from REAPER | Run `yabridgectl sync`, then re-scan `~/.vst3` |
| “Wine version too old/new” during `sync` | Wrong Wine on `PATH`; use `wineWowPackages.yabridge` |
| Plugin GUI missing text | `winetricks corefonts` in the prefix |
| GUI does not redraw | `winetricks dxvk` in the prefix |
| Drag-and-drop onto plugin fails | `editor_force_dnd = true` in `~/.vst3/yabridge/yabridge.toml` |
| Licence not found | Start iLok License Manager; do not recreate the prefix |
| XRuns under load | Check the `realtime` group and `security.pam.loginLimits` |
