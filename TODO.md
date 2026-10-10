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

