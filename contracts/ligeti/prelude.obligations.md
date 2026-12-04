---
modules: [Ligeti]
---
# ligeti.prelude

## Purpose

The top-level `Ligeti` module and `use Ligeti`. Modules are namespaced by
component (record `component-directories`), so a script would otherwise
spell out `Ligeti.Tree.Note` and `Ligeti.Indicators.Markup` everywhere.
`use Ligeti` aliases the commonly used modules to their short names and
imports one thing, the shorthand sigil `~L`. The alias list is public API
and is frozen at 1.0. `Ligeti` also offers three shortcuts from a score to
`.ly` text, a file, or compiled output.

### ligeti.prelude.I1 — use Ligeti adds exactly the recorded aliases and the ~L sigil
- **scope:** `use Ligeti`
- **must:** add exactly the aliases listed in record `prelude-aliases-v1`, each pointing at its namespaced module, and import exactly `Ligeti.Shorthand.sigil_L/2`. Nothing else is imported, and no module attributes or definitions are injected into the caller
- **kind:** functional
- **record:** prelude-aliases-v1
- **status:** active

### ligeti.prelude.I2 — only and except narrow the alias set
- **scope:** `use Ligeti, only: [...]`, `use Ligeti, except: [...]`
- **must:** `only:` adds just the named short aliases, and `except:` adds all but the named ones. `:sigil_L` may be named in either list to control the import. Naming an alias that isn't in the recorded list raises `ArgumentError` at compile time. Passing both options raises `ArgumentError`
- **kind:** functional
- **status:** active

### ligeti.prelude.I3 — Every alias resolves to a public, documented module
- **scope:** the alias list in record `prelude-aliases-v1`
- **must:** each aliased module exists, is not `@moduledoc false`, and belongs to exactly one component's `modules:` front matter
- **kind:** functional
- **status:** active

### ligeti.prelude.I4 — Default aliases never shadow Elixir or OTP modules
- **scope:** the default alias set of `use Ligeti`
- **must:** contain no short name that is also a module in Elixir's or OTP's standard library for the supported Elixir version (for example `Duration`, which Elixir 1.17+ defines). Such modules are only available through `only:`
- **kind:** functional
- **record:** prelude-aliases-v1
- **status:** active

### ligeti.prelude.I5 — Three shortcuts from a score to output
- **scope:** `Ligeti.to_lilypond/2`, `Ligeti.write/2`, `Ligeti.compile/2`
- **must:** accept a `Ligeti.Tree.Score` or a `Ligeti.LilypondFile`, and wrap a bare score in `Ligeti.LilypondFile.new/1` with defaults. Each returns exactly what `Ligeti.Formatter.to_string/2`, `Ligeti.LilypondFile.write/2` and `Ligeti.Compiler.compile/2` return for that file and those options, and raises exactly what they raise. Any other input raises `Ligeti.Error.Structure`
- **kind:** functional
- **record:** prelude-shortcuts
- **status:** active
