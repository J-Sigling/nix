# 1. Nix for programmers

Nix is a small, lazy, functional language whose only purpose is to describe
builds and configurations. If you know Rust, Python or C#, most of it maps onto
ideas you already have.

The single most important sentence: **a Nix file is one expression, and it
evaluates to one value.** There are no statements, no `main`, no early return.

## Values you already know

| Nix | Rust | Python | C# | Notes |
|-----|------|--------|----|-------|
| `42`, `"hi"`, `true` | `42`, `"hi"`, `true` | same | same | Integers, strings, bools, floats, paths |
| `[ 1 2 3 ]` | `vec![1,2,3]` | `[1,2,3]` | `new[]{1,2,3}` | Lists (space-separated, no commas) |
| `{ a = 1; b = "x"; }` | `struct { a: i32, b: String }` | `{"a":1,"b":"x"}` | `new Dictionary<string,object>{...}` | An **attribute set** ("attrset") |
| `x.y.z` | `x.y.z` | `x["y"]["z"]` | `x.Y.Z` | Attribute access |
| `x.y or 0` | `x.y.unwrap_or(0)` | `x.get("y", 0)` | `x.TryGet("y", out var v) ? v : 0` | Default when missing |
| `x ? y` | `x.y.is_some()` | `"y" in x` | `x.ContainsKey("y")` | "Has attribute?" |

Attrsets are the workhorse. A flake, a module, a package set — they are all
attrsets. There is no static type checking: the same key may hold a function in
one place and a string in another. Think `Dictionary<string, Value>`.

## Functions are values, and they are curried

```nix
# A function of one argument:
double = x: x * 2;

# "Curried": a function that returns a function.
add = a: b: a + b;
add 1 2       # 3 —— parsed as (add 1) 2
```

The last line matters. `add 1 2` is **not** "call `add` with two arguments"; it
is "call `add` with `1`, get a function back, call that with `2`."

You rarely write `f a b` in Nix. Instead you pass an **attrset** as the single
argument, which is how "named arguments" are done:

```nix
mkShell = { name, version, extra ? [] }: "${name}-${version}";
mkShell { name = "foo"; version = "1.0"; }   # extra defaults to []
```

The `?` is a default value. The unnamed form is also common:

```nix
{ name, version, ... }: ...   # the `...` accepts & ignores extra keys
```

That `...` is why NixOS modules are written `{ config, pkgs, ... }:` — the
module system passes *many* arguments and you only name the ones you need.

Rust / Python equivalents:

```rust
// Rust closures; currying by returning a closure
let add = |a| move |b| a + b;
let shell = |name: &str, version: &str| format!("{name}-{version}");
```

```python
# Python has no currying by default, but functools.partial is the same idea
def add(a): return lambda b: a + b
shell = lambda name, version, extra=[]: f"{name}-{version}"
```

## `let ... in` is just local bindings

```nix
let
  x = 1;
  y = x + 1;
in
  x + y            # 3
```

Equivalent to a block with `let` bindings whose value is the final expression.
Bindings may reference each other (they are lazy).

## `import` evaluates a file

```nix
rustLib = import ./lib/rust.nix { inherit nixpkgs flake-utils; };
```

`./lib/rust.nix` is a *value*: usually a function. `import` evaluates the file
and returns it. The following `{ ... }` then **calls** it. So the line above
means "load the function in rust.nix, then call it with these dependencies."

Think of `import` as `include!`-that-returns-a-value, or Python's
`importlib.import_module`.

## `with` imports names into scope

```nix
environment.systemPackages = with pkgs; [ vim git jq ];
```

`with pkgs;` is like `use pkgs::*;` in Rust, `from pkgs import *` in Python, or
`using static` in C#. It makes `pkgs.vim` reachable as `vim`. It is convenient
but hides where names come from; modern style prefers `pkgs.vim`.

## `//` merges two attrsets (shallow!)

```nix
{ a = 1; b = 2; } // { b = 3; c = 4; }
# => { a = 1; b = 3; c = 4; }   (right wins, keys are unique)
```

It is a **shallow** merge: nested attrsets are *replaced*, not merged.

```rust
// Rust: HashMap::extend, right wins
a.extend(b);
```

```python
# Python: dict update, right wins
a | b          # or a.update(b)
```

Deep merging is *not* what `//` does — that is the module system's job (guide 3).

## Laziness

Nix evaluates on demand. A binding is a *thunk* until something forces it. This
is why flakes can contain `self` (the flake referencing its own outputs) and
why `config` can reference values defined "later".

```rust
// Rust: laziness is opt-in
let x = std::cell::LazyCell::new(|| expensive());
```

```python
# Python: generators are lazy
def numbers():
    yield expensive()
```

You do not opt into laziness for individual values; the whole language is lazy.
Only what you actually read gets evaluated.

## Strings

```nix
"hello ${name}"        # interpolation, like Rust's format!("hello {name}")
''
  multi
  line ${name}
''
```

## `if` is an expression

```nix
message = if n > 0 then "positive" else "non-positive";
```

There is no `else if` keyword chain; nest `if`.

## A mostly-real example

Here is the shape of [`modules/_lib/rust.nix`](../modules/_lib/rust.nix), which
is *a function that returns a function that returns an attrset*:

```nix
{ nixpkgs, flake-utils, rust-overlay }:     # 1. dependencies
system:                                      # 2. target system
let
  pkgs = import nixpkgs { inherit system; };
in
{
  mkRustShell = { ide ? "rustrover", extraBuildInputs ? [], ... }: pkgs.mkShell {
    buildInputs = [ pkgs.cargo ] ++ extraBuildInputs;
    shellHook = "echo starting ${ide}";
  };
  inherit pkgs;
}
```

In Rust terms:

```rust
fn rust_lib(deps: Deps) -> impl Fn(&str) -> RustLib {
    move |system: &str| {
        let pkgs = nixpkgs::import(deps.nixpkgs, system);
        RustLib {
            mk_rust_shell: |args: RustShellArgs| pkgs.mk_shell(args.extra_build_inputs),
            pkgs,
        }
    }
}
```

The important part is the *shape*: the file is a factory that takes its
dependencies, then its target, then produces the things it exports.

Next: [Flakes](02-flakes.md).
