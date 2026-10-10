# Noctalia: configure in the GUI, keep it in Nix

Noctalia merges two configuration layers:

1. `~/.config/noctalia/*.toml` — your declarative config, managed by Home Manager.
2. `~/.local/state/noctalia/settings.toml` — written by the GUI. It is loaded
   **last and wins** over layer 1.

Our module `modules/_home/noctalia.nix` currently ships `settings = { }`, so
layer 1 is empty and the GUI is free to write to layer 2. This is the workflow
to move what you build in the GUI into Nix.

## 1. Rebuild and start Noctalia

```bash
sudo nixos-rebuild switch --flake .#snake    # or .#nixos
```

Log out and back in; Hyprland autostarts Noctalia.

> **First rebuild only:** the Noctalia binary cache is configured through
> `nix.settings`, which only takes effect *after* this activation. So the very
> first rebuild may try to compile Noctalia. Pass the cache on that one run
> (keep it on a single line — a `\` with trailing spaces breaks the shell):
>
> ```bash
> sudo nixos-rebuild switch --flake .#snake --option extra-substituters https://noctalia.cachix.org --option extra-trusted-public-keys "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
> ```
>
> After that, `/etc/nix/nix.conf` contains the substituter and later rebuilds
> need no extra flags.

Binds: `SUPER+D` launcher, `SUPER+TAB` control center, `SUPER+Z` settings,
`ALT+TAB` window switcher.

## 2. Configure everything in the GUI

Change the bar, widgets, theme, wallpaper, etc. Every change is saved to:

```
~/.local/state/noctalia/settings.toml
```

## 3. Export it into the repo

```bash
mkdir -p modules/_home/noctalia
noctalia config export > modules/_home/noctalia/config.toml
```

(`Settings` → actions menu → `Export Config…` → `Merged User Config` does the
same thing from the GUI.)

`Export Config` writes your explicit config plus the GUI overrides, and leaves
built-in defaults out — exactly what you want to keep in dotfiles.

## 4. Point Home Manager at the file

Edit `modules/_home/noctalia.nix`:

```nix
settings = ./noctalia/config.toml;
```

Then rebuild:

```bash
sudo nixos-rebuild switch --flake .#snake
```

Home Manager runs `noctalia config validate` on the file **at build time**, so a
typo or unknown key fails the rebuild instead of silently doing nothing.

## 5. Make Nix the single source of truth

```bash
rm ~/.local/state/noctalia/settings.toml
```

Otherwise the GUI override layer keeps masking your Nix file.

## Iterating

Change in the GUI → re-export → replace `config.toml` → clear the state file →
rebuild. Check a file by hand any time with:

```bash
noctalia config validate ./modules/_home/noctalia/config.toml
```

## Notes

- `noctalia config export full` includes built-in defaults. Use it for
  inspection, not as your long-term config (it would pin defaults that upstream
  may change).
- Custom palettes are a separate HM option:
  `programs.noctalia.customPalettes.<name> = ./noctalia/palette.json;`
- If a value set in Nix does not seem to apply, inspect
  `~/.local/state/noctalia/settings.toml` — it wins over the Nix file.
