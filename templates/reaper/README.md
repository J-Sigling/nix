# Song title

REAPER session repository. The project file is the source of truth; audio media
is intentionally kept out of Git for now.

## Open the project

```bash
nix develop
```

This pins the REAPER version for this song and launches REAPER automatically.
When REAPER exits, you are left in the project shell.

Useful variants:

```bash
REAPER_NO_AUTOSTART=1 nix develop   # shell only, no REAPER
nix develop -c nix ...              # run a command, no REAPER
reaper song.RPP                     # system REAPER, outside the shell
```

The dev shell puts PipeWire's JACK client ahead of REAPER's bundled
`libjack2`, so JACK works without a separate `jackd`. If JACK still fails,
choose **ALSA** under **Options → Preferences → Audio → Device**.

## Layout

```
song.RPP      REAPER project
media/        recorded/imported audio (ignored by Git)
renders/      mixes and bounces (ignored by Git)
```

When saving, use **File → Save project as** with:

- **Create subdirectory for project**
- **Copy all media into project directory**

and keep the project's media path relative (`media/`) so the folder can move
between machines. REAPER's own default for new projects can be set in
**Project settings → Media**.

## Session notes

- Sample rate: 48 kHz
- Buffer: 128 samples
- REAPER: 7.55
- Plugins:
  - Neural DSP ... (VST3, via yabridge)

## Git

Tracked: the `.RPP`, track templates (`*.RTrackTemplate`), FX chains
(`*.RfxChain`), ReaScript (`*.lua`) and notes.

Ignored: `media/`, `renders/`, peak files (`*.reapeaks`), backups
(`*.rpp-bak`), and audio extensions.

Because the audio is not in Git, back up `media/` separately. If the song needs
to travel with its audio later, enable Git LFS and uncomment the rules in
`.gitattributes`.

Never commit `reaper-license.rk`, iLok data, or the Wine prefix.
