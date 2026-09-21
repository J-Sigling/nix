# 3. The module system

This is the single most important concept for understanding NixOS and Home
Manager. It is *not* a plugin loader that runs code; it is a **merge engine for
configuration**.

## A module is a function from context to config

```nix
# modules/nixos/desktop.nix (simplified)
{ config, pkgs, ... }:
{
  programs.hyprland.enable = true;
  services.blueman.enable = true;
}
```

A module is a function `{ config, pkgs, ... } -> { ... }`. The arguments are
injected by the module system. The returned attrset is a **configuration
fragment**.

## Thousands of fragments are merged into one `config`

You give `nixosSystem` a list of modules. The module system:

1. collects every fragment,
2. discovers every **option** that was declared (its type, default, docs),
3. **deep-merges** all values for each option,
4. produces a single `config` attrset that is the final system.

```mermaid
flowchart TD
    M1["common.nix<br/>environment.systemPackages = [vim]"] --> MERGE
    M2["desktop.nix<br/>programs.hyprland.enable = true"] --> MERGE
    M3["users/siglaz.nix<br/>users.users.siglaz = {...}"] --> MERGE
    M4["home.nix<br/>home-manager.*"] --> MERGE
    M5["nixpkgs modules<br/>(boot, systemd, ...)"] --> MERGE
    MERGE["module system<br/>deep merge"] --> CFG["config<br/>(the full system)"]
    CFG --> TOP["config.system.build.toplevel"]
```

Unlike `//` (shallow), the module system merges *nested* attrsets. If two
modules set different sub-keys of `services.pipewire`, both survive.

## `imports` composes modules

A module can include others:

```nix
{
  imports = [
    ./common.nix
    ./desktop.nix
  ];
  # ... own config ...
}
```

This is how `base.nix` bundles the shared features:

```nix
flake.modules.nixos.base = {
  imports = [
    self.modules.nixos.common
    self.modules.nixos.desktop
    self.modules.nixos.greetd
    self.modules.nixos.siglaz
    self.modules.nixos.home
  ];
};
```

`imports` are **not** "run this file". They mean "merge that module's fragment
into mine". In DI terms, it is composing service-registration modules.

## Conflict resolution: priorities

Because everything is merged, two modules can fight. The module system resolves
conflicts by priority:

```nix
nixpkgs.config.allowUnfree = true;                 # normal priority
boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;  # weaker
networking.hostName = lib.mkForce "fixed";         # stronger, wins
services.foo.enable = lib.mkIf cfg.enableSomething true;  # conditional
```

| Helper | Meaning | Rest-of-program analogy |
|--------|---------|-------------------------|
| `mkDefault x` | low priority (overridable) | a default in a base config object |
| `mkForce x` | high priority (overrides all) | `new config` replacing config |
| `mkIf cond x` | value only if `cond` | `if` around a `Configure` call |
| `mkMerge [ ... ]` | merge a list of fragments | combining several config blocks |

If two modules define the *same* option at the *same* priority with different
values, evaluation fails — that is the module system protecting you from
ambiguity.

## `config` is the merged result

A module can read the final configuration through its `config` argument:

```nix
{ config, ... }:
{
  networking.firewall.allowedTCPPorts =
    if config.services.nginx.enable then [ 80 ] else [ ];
}
```

Reading `config` inside a module is lazy: it does not evaluate other modules
immediately. This is what makes cross-module references (and `self` in the
dendritic pattern) work.

## Options must be declared

Every setting belongs to an option declared somewhere, which gives it a type
and a default. In NixOS, `programs.hyprland.enable` is declared by nixpkgs. When
you write your own module you can declare your own options:

```nix
{ lib, ... }:
{
  options.myFeature.port = lib.mkOption {
    type = lib.types.port;
    default = 8080;
    description = "Port for my feature";
  };
}
```

This is exactly what `flake-parts` uses to declare `flake.modules`,
`perSystem`, `flake.nixosConfigurations`, and so on.

## The DI analogy, spelled out

If you have used a DI/options framework, mapping is direct:

| Nix module system | ASP.NET Core / WebApplicationBuilder |
|-------------------|--------------------------------------|
| a module | a `ConfigureXyzOptions` extension method |
| `options.foo = ...` | `services.Configure<Foo>(o => ...)` |
| `imports = [ ... ]` | calling several `AddXyz()` registration methods |
| option priorities (`mkDefault`/`mkForce`) | `PostConfigure` / last-registration-wins |
| `config` | the built `IConfiguration` / `IOptions<T>` after all configure calls |
| conflicting definitions at equal priority | startup validation error |

In Rust, think of a builder whose `build()` validates and returns a single
`Config`, with compile-time-ish errors for ambiguity.

## Two module systems live here

This repo uses **two** module systems at once:

1. **flake-parts** — organizes the flake outputs (guide 4).
2. **NixOS / Home Manager** — organizes the machines and user environments.

They nest: a flake-parts module can *contain* a NixOS module (a "deferred
module") to be evaluated later by `nixosSystem`. That is precisely what
`flake.modules.nixos.<name> = { pkgs, ... }: { ... }` is doing.

Next: [the dendritic pattern](04-dendritic-pattern.md).
