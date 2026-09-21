# TODO

## Formatter

Add some kind of formatter in the future so `nix fmt` works.

Candidates to decide between when we do:

- `pkgs.nixfmt-tree` — RFC 166 style, no configuration.
- `treefmt-nix` — configurable (width/indent/strict, include/exclude, multiple formatters).

Then run `nix fmt` and commit the formatting separately.
