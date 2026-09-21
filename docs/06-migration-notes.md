# 6. Migration notes

This document records what changed when the repository was restructured into the
dendritic pattern, and — importantly — proves the result builds the same thing.

## TL;DR

- The **build is byte-for-byte identical**: the NixOS system derivations and the
  Linux dev shells hash to exactly the same store paths as before.
- `flake.nix` shrank from 89 lines to a ~10-line entry point.
- Every feature now lives in its own file under `modules/`.
- Two inputs were added: `flake-parts` and `import-tree`.
- Templates were converted to the same style.
- No functionality was added or removed.

## Equivalence proof

Evaluated before and after on the same `flake.lock`. A NixOS system store path
is a cryptographic hash of the *entire* configuration, so identical paths mean
identical systems.

| Output | Before = After |
|--------|----------------|
| `nixosConfigurations.nixos.config.system.build.toplevel` | `/nix/store/zjdcrxj24xnziw3p1a5xypxmap4qk692-nixos-system-nixos-25.11.20260630.b6018f8.drv` |
| `nixosConfigurations.snake.config.system.build.toplevel` | `/nix/store/jrn7lqma0qhhgdvph93882l2f1kjbhnv-nixos-system-snake-25.11.20260630.b6018f8.drv` |
| `devShells.x86_64-linux.default` | `/nix/store/ggrs93hiv8j3m7qws3r43hpyc7yy1gw2-nix-shell.drv` |
| `devShells.aarch64-linux.default` | `/nix/store/sp0f24ycwkax8yfl2lych4xnaw16r3qy-nix-shell.drv` |

> These hashes are tied to the current `flake.lock`. If you `nix flake update`,
> they will change because nixpkgs changes — that is expected and unrelated to
> the restructure.

The Darwin dev shells fail to evaluate on Linux both **before and after** (nixpkgs
refuses to evaluate an unsupported host). That is pre-existing, not a regression.

## Structural changes

| Before | After |
|--------|-------|
| `flake.nix` contained inputs, all outputs, lib, templates, devShells | `flake.nix` only wires inputs and `import-tree` |
| `hosts/configuration.nix` was a central import hub | split into `modules/nixos/*`, bundled by `modules/nixos/base.nix` |
| `hosts/<host>/host.nix` | `modules/hosts/<host>.nix` |
| `modules/*.nix` (never auto-imported) | `modules/nixos/*.nix`, registered as `flake.modules.nixos.<name>` |
| `home/siglaz/*.nix` | plain modules in `modules/_home/`, published by `modules/home.nix` |
| `lib/*.nix` imported manually in `flake.nix` | plain functions in `modules/_lib/`, exposed by `modules/lib.nix` |
| `hosts/<host>/hardware-configuration.nix` | `modules/_hardware/<host>.nix` |
| added feature = edit a hub file | added feature = add a file |

## Deliberate design decisions

### 1. `specialArgs` were removed

The old flake passed `hostname` and `pkgsUnstable` out-of-band through
`specialArgs` / `home-manager.extraSpecialArgs`. That is the dendritic
anti-pattern "specialArgs pass-through": values that could be modules were
injected invisibly.

- `hostname` became a one-line inline module in each host file.
- `pkgsUnstable` became `modules/nixos/pkgs-unstable.nix`, which sets
  `_module.args.pkgsUnstable`. `modules/nixos/home.nix` then forwards it to
  Home Manager via `extraSpecialArgs`, as before.

The package set and hostname produced are identical, so the build did not
change.

### 2. Home Manager modules stay plain, imported by path

`modules/_home/*.nix` are plain Home Manager modules. They are *published* under
`flake.modules.homeManager.*` by `modules/home.nix`, but
`modules/nixos/home.nix` imports them by path.

Reason: Home Manager merges list options such as `home.packages` in module
order. Registry-wrapped modules (`deferredModule`s) merge in a different
position relative to Home Manager's built-in modules, which changed the
`home-manager-path` hash and therefore the whole system hash. Importing the
plain modules by path reproduces the original order exactly. This is the one
intentional exception to "reference by name"; it is documented inline.

If you ever prefer purity over identical hashes, you can switch
`modules/nixos/home.nix` to reference `self.modules.homeManager.*` instead — the
system will behave identically, but its store path will differ.

### 3. `lib` keeps its `lib.<language>.<system>` shape

flake-utils' `eachDefaultSystem` **transposes** the attrset it returns:
`eachDefaultSystem (system: { rust = ...; })` becomes `{ rust.<system> = ...; }`.
The new `modules/lib.nix` therefore keeps all languages inside one call, so the
public API `lib.rust.<system>.mkRustShell` is unchanged and existing templates
keep working.

### 4. Templates became dendritic

`templates/{rust,python,blender}` now have their own `flake.nix` +
`modules/` tree. They still consume the published builders through the
`nix-lib` input, so a generated project has no dependency on this repository's
internal layout. `templates/rust/flake.lock` was deleted because the template's
inputs changed; a lock is generated on first use.

### 5. Expected warnings

- `nix flake check` prints `warning: unknown flake output 'modules'`. This is
  unavoidable when using `flake-parts.flakeModules.modules` (the registry is a
  non-standard output) and is harmless.
- The NVIDIA module still sets the deprecated `hardware.opengl.*` options,
  producing rename warnings. The options are aliases of `hardware.graphics.*`,
  so the build is unaffected. Renaming them is a good, separate follow-up.

## How to review or revert

```bash
git status          # see everything that changed
git diff --stat
git diff            # full diff
git checkout -- .   # discard all changes (returns to the old structure)
```

Because the build hashes are unchanged, you can confidently run:

```bash
nixos-rebuild build --flake .#nixos
nixos-rebuild build --flake .#snake
```

and diff the results against your current system before switching.

## Suggested follow-ups

1. Rename `hardware.opengl.*` to `hardware.graphics.*` in
   `modules/nixos/nvidia.nix` and re-verify the hash (it should not change).
2. Add `formatter = pkgs.nixfmt-rfc-style;` to `modules/flake-parts.nix` so
   `nix fmt` works.
3. Consider `nix flake check` in CI to keep the registry type-checked.
