---
modules: [Ligeti]
---
# ligeti.prelude

## Purpose

The top-level `Ligeti` module and `use Ligeti`. Modules are namespaced by
component (record `component-directories`), so a script would otherwise
spell out `Ligeti.Tree.Note` and `Ligeti.Indicators.Markup` everywhere.
`use Ligeti` aliases the commonly used modules to their short names. It
imports nothing, and the list of aliases is part of the public API.

### ligeti.prelude.I1 — use Ligeti adds exactly the recorded aliases
- **scope:** `use Ligeti`
- **must:** add exactly the aliases listed in record `prelude-aliases`, each pointing at its namespaced module, and nothing else. No functions or macros are imported, and no other module attributes or definitions are injected into the caller
- **kind:** functional
- **record:** prelude-aliases
- **status:** active

### ligeti.prelude.I2 — only and except narrow the alias set
- **scope:** `use Ligeti, only: [...]`, `use Ligeti, except: [...]`
- **must:** `only:` adds just the named short aliases, and `except:` adds all but the named ones. Naming an alias that isn't in the recorded list raises `ArgumentError` at compile time. Passing both options raises `ArgumentError`
- **kind:** functional
- **status:** active

### ligeti.prelude.I3 — Every alias resolves to a public, documented module
- **scope:** the alias list in record `prelude-aliases`
- **must:** each aliased module exists, is not `@moduledoc false`, and belongs to exactly one component's `modules:` front matter
- **kind:** functional
- **status:** active

### ligeti.prelude.I4 — Default aliases never shadow Elixir or OTP modules
- **scope:** the default alias set of `use Ligeti`
- **must:** contain no short name that is also a module in Elixir's or OTP's standard library for the supported Elixir version (for example `Duration`, which Elixir 1.17+ defines). Such modules are only available through `only:`
- **kind:** functional
- **record:** prelude-aliases
- **status:** active
