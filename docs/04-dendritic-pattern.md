# 4. The dendritic pattern

The word comes from *dendrite* (a tree branch). The idea: instead of a big
`flake.nix` that imports a tree of files, **the folder tree itself is the
configuration**, and every file is a self-contained module that registers
itself into the flake.

It is a convention, not a library. It needs two small building blocks.

## Building block 1: `import-tree`

```nix
inputs.import-tree ./modules
```

`import-tree` walks the `./modules` directory **recursively** and returns a
module that imports every `.nix` file it finds. No manual `imports` list. Add a
file → it is part of the flake. Delete a file → the feature is gone.

Paths containing `/_` are skipped. That gives you a place to put helpers that
are *not* modules:

```
modules/_lib/rust.nix        # a plain function, skipped
modules/_home/noctalia.nix   # a plain Home Manager module, skipped
modules/_hardware/nixos.nix  # generated hardware report, skipped
```

## Building block 2: `flake-parts` and the registry

`flake-parts` turns the flake outputs into a module system. Every module gets
`inputs`, `config`, `self`, and can define outputs. The feature this repo uses
most is the **class-keyed module registry**, enabled with:

```nix
imports = [ inputs.flake-parts.flakeModules.modules ];
```

It adds an option `flake.modules.<class>.<name>`, where `<class>` is a module
class such as `nixos` or `homeManager`:

```nix
# modules/nixos/desktop.nix
{ ... }:
{
  flake.modules.nixos.desktop = { pkgs, ... }: {
    programs.hyprland.enable = true;
    services.blueman.enable = true;
  };
}
```

Because `flake.*` are flake outputs, `flake.modules.nixos.desktop` is also
reachable as **`self.modules.nixos.desktop`** — the "registry lookup".

> **DI analogy.** This is exactly a type-checked service registry:
> `flake.modules.nixos.desktop` registers a service under the key
> `nixos/desktop`; `self.modules.nixos.desktop` resolves it. `import-tree` is
> the assembly scanner that finds all registrations automatically.

## The rules of the pattern

1. **Every non-entry `.nix` file is a module** of the top-level configuration
   (here: flake-parts). Entry points are `flake.nix` and `default.nix`.
2. **One feature per file**, across every class it touches. A feature can
   publish a NixOS module *and* a Home Manager module and a package, all in one
   file, if they belong together.
3. **Reference by name, not by path.** Consumers use
   `self.modules.nixos.<name>`; they never write `../../../some/file.nix`.
4. **File paths are free.** Rename/move/split files whenever you like; nothing
   references them.
5. **Helpers live under `/_`** so the auto-importer ignores them.

## Before and after

**Before** — a god flake and a central import hub:

```
flake.nix ── lists every nixosConfiguration, lib, template, devShell
hosts/configuration.nix ── imports ../modules/{common,desktop,greetd,user}.nix
                        └── imports ../home/siglaz/{common,packages,...}.nix
```

Adding a feature meant editing a hub file; moving a feature meant fixing paths.

**After** — a tree of self-registering modules:

```mermaid
flowchart TD
    F["flake.nix"] --> IT["import-tree ./modules"]
    IT --> A["modules/nixos/common.nix"]
    IT --> B["modules/nixos/desktop.nix"]
    IT --> C["modules/nixos/home.nix"]
    IT --> D["modules/hosts/nixos.nix"]
    A --> RA["flake.modules.nixos.common"]
    B --> RB["flake.modules.nixos.desktop"]
    C --> RC["flake.modules.nixos.home"]
    D --> NC["flake.nixosConfigurations.nixos"]
    RA --> BASE["flake.modules.nixos.base<br/>(imports by name)"]
    RB --> BASE
    RC --> BASE
    BASE --> NC
```

## What a host looks like

A host is just another module. It names the features it composes:

```nix
# modules/hosts/snake.nix
{ self, inputs, ... }:
{
  flake.nixosConfigurations.snake = inputs.nixpkgs.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      ../_hardware/snake.nix          # generated hardware report
      self.modules.nixos.base         # common + desktop + greetd + user + home
      self.modules.nixos.nvidia       # snake-only feature
      inputs.home-manager.nixosModules.home-manager
      { networking.hostName = "snake"; }
    ];
  };
}
```

No path to `nvidia.nix`; just the name `nvidia`.

## Why it scales

- **Locality.** One feature, one file. Open it, understand it.
- **No merge conflicts on import lists.** There is no central list.
- **Discoverability.** The directory structure documents the system.
- **Reuse.** `flake.modules.*` are real flake outputs, so other flakes can
  import them by name too.
- **Refactor freedom.** Reorganize folders without touching references.

## The one deliberate exception in this repo

The Home Manager feature modules live as **plain** modules under
`modules/_home/` and are imported **by path** from `modules/nixos/home.nix`,
while still being *published* by name in `modules/home.nix`.

Why? Home Manager merges list options such as `home.packages` **in module
order**. Wrapping modules in the registry changes that order, which changes the
resulting `home-manager-path` store path (same packages, different build hash).
Importing the plain modules by path preserves the exact original build. The
dendritic pattern explicitly allows such exceptions ("fanaticism" is listed as
an anti-pattern); document them and move on.

Next: [repository map](05-repo-map.md).
