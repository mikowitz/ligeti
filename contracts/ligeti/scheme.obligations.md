---
modules: [Ligeti.Scheme, Ligeti.Scheme.Raw]
---
# ligeti.scheme

## Purpose

Encodes Elixir values as LilyPond-embedded Scheme, for use in `\override`,
`\set`, `\tweak`, markup overrides and score layout settings. The encoding is
a persisted format: the formatter's output is only as stable as these
strings. `Ligeti.Scheme.Raw` passes text through verbatim as an escape hatch.

### ligeti.scheme.I1 — Top-level values encode to fixed literal forms
- **scope:** `Ligeti.Scheme.encode/1`
- **must:** prefix every value with `#`: `true → "##t"`, `false → "##f"`, a number as `#4` / `#4.5` / `#-1`, a string as `#"Vln."`, a non-boolean atom as `#'symbol` (`:center → "#'center"`), a `{a, b}` tuple as a quoted pair `#'(a . b)`, a list as a quoted list `#'(a b c)`, and a `Ligeti.Duration` as `#(ly:make-moment n/d)`
- **kind:** persisted-format
- **record:** scheme-value-forms
- **status:** active

### ligeti.scheme.I2 — Values nested inside a quoted pair or list are not re-quoted
- **scope:** `Ligeti.Scheme.encode/1` for nested tuples and lists
- **must:** inside a quoted form, atoms are bare symbols, booleans are `#t`/`#f`, numbers are bare (negatives included), strings are double-quoted, and nested pairs and lists carry no `#'`. So `[{:a, 1}, {:b, [true, "x"]}] → "#'((a . 1) (b . (#t \"x\")))"`
- **kind:** persisted-format
- **status:** active

### ligeti.scheme.I3 — Strings are escaped
- **scope:** `Ligeti.Scheme.encode/1` for strings at any depth
- **must:** escape `\` as `\\` and `"` as `\"`, and encode a newline as `\n`. Property: decoding the emitted string literal by Scheme string rules returns the original string
- **kind:** functional
- **status:** active

### ligeti.scheme.I4 — Floats use a shortest round-trip form
- **scope:** `Ligeti.Scheme.encode/1` for floats
- **must:** print the shortest decimal that reads back as the same float (Elixir's `Float.to_string/1`, for example `0.1`, `1.0e-5`), never a locale-dependent or rounded form. A non-finite float cannot arise on the BEAM, so it needs no handling
- **kind:** persisted-format
- **status:** active

### ligeti.scheme.I5 — Raw values pass through, and unsupported terms raise
- **scope:** `Ligeti.Scheme.raw/1`, `Ligeti.Scheme.encode/1`
- **must:** `encode(raw("#(rgb-color 1 0 0)"))` returns the text unchanged at top level and nested. Maps, pids, functions, references and keyword lists with duplicate keys raise `Ligeti.Error.Structure` naming the term
- **kind:** functional
- **status:** active
