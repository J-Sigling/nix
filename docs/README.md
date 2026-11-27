# Guides

These pages teach the ideas behind this repository. They are written for
someone who already programs in Rust, Python or C#, and who is new to Nix.

Read them in order the first time.

| # | Guide | What you will learn |
|---|-------|---------------------|
| 1 | [Nix for programmers](01-nix-for-programmers.md) | The Nix language, translated into Rust/Python/C# |
| 2 | [Flakes](02-flakes.md) | What a flake is: a function from inputs to outputs |
| 3 | [The module system](03-the-module-system.md) | Modules as configuration fragments that get merged |
| 4 | [The dendritic pattern](04-dendritic-pattern.md) | Every file is a module; import-tree and the registry |
| 5 | [Repository map](05-repo-map.md) | Exactly where things live and where to add new things |
| 6 | [Migration notes](06-migration-notes.md) | What changed, why, and the equivalence proof |
| 7 | [REAPER and Neural DSP](07-reaper-and-neural-dsp.md) | Native REAPER, yabridge, Wine 9.21, iLok, and Git-friendly song repos |
| — | [Noctalia GUI ↔ Nix workflow](NoctaliaInstruction.md) | Configure the desktop shell in the GUI, export it into Nix |

## The one-sentence mental model

A **flake** is a pure function `inputs -> outputs`. Its outputs are built from
**modules**, which are just functions that *declare configuration*. A **module
system** merges thousands of those declarations into one final configuration.
The **dendritic pattern** is a convention that says: *put every module in its
own file under one directory, auto-import that directory, and let modules
reference each other by name instead of by file path.*

If you have used a dependency-injection container (ASP.NET Core, Spring,
`python-dependency-injector`, Rust `shaku`/`inventory`), you have already used
the same shape:

| Dendritic Nix idea | Closest programming equivalent |
|--------------------|-------------------------------|
| `import-tree ./modules` | Assembly scanning / `pkgutil.walk_packages` registering services |
| `flake.modules.nixos.web` | A named service registration in the DI container |
| `self.modules.nixos.web` | `serviceProvider.GetService("web")` |
| A host listing features | A composition root that resolves services |
| The module system merge | Applying every `Configure(...)` call to one options object |
