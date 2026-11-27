# 5. Repository map

This is the annotated version of the tree in the top-level
[`README.md`](../README.md), plus a data-flow diagram and a "where do I add
this?" cheat-sheet.

## Full tree

```
flake.nix                 Entry point: inputs + import-tree ./modules
flake.lock                Pinned inputs (generated)

modules/
  flake-parts.nix         systems = [ ... ]; per-system nixpkgs; enables registry
  lib.nix                 flake.lib.<lang>.<system> public builders
  devshells.nix           perSystem.devShells.default
  templates.nix           flake.templates.{rust,python,blender,dioxus}
  home.nix                publishes modules/_home/* to flake.modules.homeManager

  nixos/                  NixOS feature modules (published to flake.modules.nixos)
    common.nix              nix settings, locale, audio, bluetooth, docker, packages
    audio.nix               PipeWire JACK + realtime limits for music work
    desktop.nix             X11, Hyprland
    greetd.nix              greetd + regreet
    nvidia.nix              NVIDIA driver
    users/siglaz.nix        user account
    pkgs-unstable.nix       _module.args.pkgsUnstable
    home.nix                Home Manager wiring
    base.nix                imports the shared features + boot + stateVersion

  hosts/                  Machines (published to flake.nixosConfigurations)
    nixos.nix               nixosConfigurations.nixos
    snake.nix               nixosConfigurations.snake

  _lib/                   Plain builder functions (skipped by import-tree)
    rust.nix  python.nix  blender.nix
  _home/                  Plain Home Manager modules (skipped)
    common.nix  packages.nix  hyprland.nix  noctalia.nix  music.nix
    noctalia/config.toml
  _hardware/              Generated hardware reports (skipped)
    nixos.nix  snake.nix

templates/                Starter flakes
  rust/    flake.nix  modules/flake.nix  modules/shell.nix
  python/  flake.nix  modules/flake.nix  modules/shell.nix
  blender/ flake.nix  modules/flake.nix  modules/shell.nix
  reaper/  flake.nix  .gitignore  .gitattributes  README.md
  skills/dioxus/          OpenCode skill files

docs/                     These guides
```

## Build graph

```mermaid
flowchart TD
    subgraph Flake entry
      FL["flake.nix"]
      LOCK["flake.lock"]
    end

    subgraph "modules/ auto-imported"
      FP["flake-parts.nix<br/>systems + pkgs"]
      NCOMMON["nixos/common.nix"]
      NDESKTOP["nixos/desktop.nix"]
      NGREETD["nixos/greetd.nix"]
      NUSER["nixos/users/siglaz.nix"]
      NUNSTABLE["nixos/pkgs-unstable.nix"]
      NHOME["nixos/home.nix"]
      NBASE["nixos/base.nix"]
      NNVIDIA["nixos/nvidia.nix"]
      HOSNIX["hosts/nixos.nix"]
      HOSNAKE["hosts/snake.nix"]
      LIB["lib.nix"]
      SHELL["devshells.nix"]
      TMPL["templates.nix"]
      HMOD["home.nix"]
    end

    subgraph "plain modules (skipped by import-tree)"
      HLIB["_lib/*.nix"]
      HHOME["_home/*.nix"]
      HW["_hardware/*.nix"]
    end

    LOCK --> FL
    FL -->|import-tree| FP
    FP --> NCOMMON & NDESKTOP & NGREETD & NUSER & NUNSTABLE & NHOME & NBASE & NNVIDIA
    NCOMMON --> NBASE
    NDESKTOP --> NBASE
    NGREETD --> NBASE
    NUSER --> NBASE
    NHOME --> NBASE
    NUNSTABLE --> NHOME
    NHOME -->|imports by path| HHOME
    HMOD -->|publishes| HHOME
    NBASE --> HOSNIX
    NBASE --> HOSNAKE
    NNVIDIA --> HOSNAKE
    HW --> HOSNIX
    HW --> HOSNAKE
    LIB --> HLIB
    LIB --> SHELL
```

## Data flow for a single machine

```mermaid
sequenceDiagram
    participant U as You
    participant N as nixos-rebuild
    participant F as flake.nix
    participant R as modules registry
    participant M as NixOS module system
    U->>N: nixos-rebuild switch --flake .#snake
    N->>F: evaluate outputs
    F->>R: import-tree loads every module
    R->>M: nixosSystem.modules = [base, nvidia, hardware, ...]
    M->>M: deep-merge all fragments into one config
    M-->>N: config.system.build.toplevel (a derivation)
    N-->>U: build + activate
```

## "Where do I add...?"

| I want to... | Do this |
|--------------|---------|
| Add a system option for all machines | New `modules/nixos/<feature>.nix`, then add it to `modules/nixos/base.nix`'s `imports` |
| Add a machine-only option | New `modules/nixos/<feature>.nix`, then add `self.modules.nixos.<feature>` to that host |
| Add a new machine | New `modules/hosts/<name>.nix` with a `flake.nixosConfigurations.<name>` |
| Add a user package | `modules/_home/packages.nix` |
| Add a new Home Manager program | New `modules/_home/<program>.nix`, publish it in `modules/home.nix`, import it in `modules/nixos/home.nix` |
| Add a dev-shell builder | Add a function file under `modules/_lib/`, expose it in `modules/lib.nix` |
| Add a project template | New folder under `templates/`, register it in `modules/templates.nix` |
| Use a new external flake | Add it to `inputs` in `flake.nix`, run `nix flake lock` |

## Verify your change

```bash
nix flake check --no-build                 # does everything still evaluate?
nixos-rebuild build --flake .#nixos        # build without switching
nixos-rebuild build --flake .#snake
nix develop                                # the repo shell still works
```

Next: [migration notes](06-migration-notes.md).
