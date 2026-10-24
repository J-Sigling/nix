# TODO

## Formatter

Add some kind of formatter in the future so `nix fmt` works.

Candidates to decide between when we do:

- `pkgs.nixfmt-tree` — RFC 166 style, no configuration.
- `treefmt-nix` — configurable (width/indent/strict, include/exclude, multiple formatters).

Then run `nix fmt` and commit the formatting separately.

## File manager

Add `yazi` as the file manager.

## Email TUI

Add an email TUI, `aerc` is the current candidate. Decide between:

- `aerc` — actively developed, good defaults, supports multiple accounts.
- `neomutt` — very mature, highly configurable, steeper learning curve.
- `mutt` — classic, widely used, less actively developed.

Pick one, then wire it up in the NixOS config.

## Dagger derivation

Promote the vendored `dagger` CLI derivation into the shared library so every
project stops copying it:

- Move the `stdenvNoCC.mkDerivation` recipe (fetch the official release tarball
  `dagger_v<version>_<platform>.tar.gz` with per-platform hashes) out of
  `setops-rs/flake.nix` and `SewerSnake_assets/flake.nix` into
  `modules/_lib/dagger.nix`.
- Expose it as `flake.lib.dagger.<system>` via `modules/lib.nix`, alongside
  `rust` / `python` / `blender`.
- Keep the engine version in sync with the `engineVersion` in each project's
  `dagger.json`. Current pinned version: **0.21.10**.

## JetBrains GUI libraries

The X11/JCEF runtime libraries a JetBrains IDE (PyCharm/RustRover) needs on
NixOS are duplicated across projects:

- `modules/_lib/rust.nix` — `guiLibs` + `markdownPreviewLibs`
- `SewerSnake_assets/flake.nix` — `jetbrainsLibs` (plus the launch pattern:
  set `LD_LIBRARY_PATH`, unset `LD_PRELOAD`, run the Toolbox launcher).

Factor them into one shared definition (e.g. `lib.jetbrains.libs`, or a
`mkJetBrainsShell` helper) so every IDE-launching shell uses the same library
list and `LD_LIBRARY_PATH`.

