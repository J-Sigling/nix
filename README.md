# Personal Nix / NixOS configuration

This repository builds two NixOS machines (`nixos` and `snake`) and publishes
reusable development-environment builders (Rust, Python, Blender) plus project
templates.

It is written in the **dendritic pattern**: every file under `modules/` is a
small, self-contained module that registers itself with the flake. There is no
central import list — the directory tree *is* the configuration.

> New to Nix, or to this repo? Start with the guides in [`docs/`](docs/). They
> explain every concept using Rust, Python and C# analogies, with diagrams.

## Layout

```
flake.nix                Entry point. Imports ./modules automatically.
flake.lock               Pinned versions of every input (auto-generated).

modules/                 Everything that makes up the flake.
  flake-parts.nix          Systems + per-system nixpkgs settings.
  lib.nix                  Public builders: lib.rust / lib.python / lib.blender
  devshells.nix            `nix develop` shell for this repo.
  templates.nix            Project templates exposed via `nix flake init`.
  home.nix                 Publishes the Home Manager modules by name.
  nixos/                   NixOS feature modules (plain registry entries).
    common.nix               Nix settings, locale, audio, packages, ...
    audio.nix                PipeWire JACK + realtime limits for music work.
    desktop.nix              X11 / Hyprland.
    greetd.nix               greetd + regreet display manager.
    nvidia.nix               NVIDIA driver (used only by `snake`).
    users/siglaz.nix         The user account.
    pkgs-unstable.nix        Provides the `pkgsUnstable` argument.
    home.nix                 Wires Home Manager into NixOS.
    base.nix                 Bundles the shared features.
  hosts/                   One file per machine.
    nixos.nix                `nixosConfigurations.nixos`
    snake.nix                `nixosConfigurations.snake`
  _lib/                    Plain functions (skipped by import-tree).
    rust.nix  python.nix  blender.nix
  _home/                   Plain Home Manager modules (skipped too).
    common.nix  packages.nix  hyprland.nix  noctalia.nix  music.nix
    noctalia/config.toml
  _hardware/               `nixos-generate-config` output (skipped too).
    nixos.nix  snake.nix

templates/               Starter flakes. rust/python/blender are dendritic;
                         reaper is a plain song-repo skeleton.
docs/                    The guides.
```

## High-level structure

```mermaid
flowchart TD
    F["flake.nix<br/>inputs + import-tree"] --> M["modules/**"]
    M --> R["flake.modules.nixos.NAME<br/>flake.modules.homeManager.NAME"]
    M --> P["perSystem.*<br/>flake.lib.*<br/>flake.templates.*"]
    R --> H1["nixosConfigurations.nixos"]
    R --> H2["nixosConfigurations.snake"]
    P --> T["templates / devShells / lib"]
```

## Common commands

```bash
# Build / switch a machine
nixos-rebuild build   --flake .#nixos     # safe: build, do not activate
nixos-rebuild switch  --flake .#nixos
nixos-rebuild switch  --flake .#snake

# Enter the repo's dev shell
nix develop

# Evaluate & type-check the whole flake without building anything
nix flake check --no-build

# Show what the flake provides
nix flake show

# Start a new project from a template (local, before pushing to GitHub)
mkdir my-proj && cd my-proj
nix flake init -t /path/to/this/repo#python
```

## Golden rules for editing

1. **Adding a feature = adding a file.** Drop a `.nix` file under `modules/`
   and register it under `flake.modules.nixos.<name>`.
2. **Nothing imports by relative path** except `_`-prefixed helper folders.
3. **Hosts are tiny.** A host lists the feature *names* it wants.
4. **Never put a plain function or a NixOS module directly under `modules/`** —
   import-tree would try to load it as a flake-parts module. Put it under a
   `_`-prefixed folder instead (that is what `_lib`, `_home` and `_hardware`
   are for).

Read on in [`docs/`](docs/) for the *why*.
