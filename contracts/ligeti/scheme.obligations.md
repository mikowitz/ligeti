---
modules: [Ligeti.Scheme, Ligeti.Scheme.Raw, Ligeti.Scheme.Var, Ligeti.Scheme.Call, Ligeti.Scheme.Vector]
---
# ligeti.scheme

## Purpose

Encodes Elixir values as LilyPond-embedded Scheme, for use in `\override`, `\set`, `\tweak`, markup overrides and score layout settings. The encoding is a persisted format, so the formatter's output is only as stable as these strings.

Plain Elixir data encodes as quoted Scheme data. Four small structs cover what plain data cannot express. They are built with `var/1`, `call/2`, `vector/1` and `raw/1` on `Ligeti.Scheme`:

- `Var` is a Scheme variable such as `UP`, `FLAT` or `red`.
- `Call` is a procedure call such as `(rgb-color 1 0 0)`.
- `Vector` is a Scheme vector.
- `Raw` is verbatim text, the escape hatch.

Var, Call and Raw are *evaluated* values, as are the moment and pitch encodings. When one of them sits inside a list, the list switches from quote to quasiquote, so it is never silently read as data (record `scheme-quasiquote`). Every encoding failure raises `Ligeti.Error.Scheme`.

### ligeti.scheme.I1 — Top-level values encode to fixed literal forms
- **scope:** `Ligeti.Scheme.encode/1` at the top level
- **must:** prefix every value with `#`:

  | Value | Encoding |
  |---|---|
  | `true`, `false` | `"##t"`, `"##f"` |
  | a number | `#4`, `#4.5`, `#-1` |
  | a string | `#"Vln."` |
  | a non-boolean atom | `#'symbol` (`:center → "#'center"`, `:left_align → "#'left-align"`) |
  | a `{a, b}` tuple | the quoted pair `#'(a . b)` |
  | a list | the quoted list `#'(a b c)`, or `#'()` when empty |
  | `vector([false, true, true])` | `##(#f #t #t)` |
  | `var(:UP)` | `#UP` |
  | `call(:rgb_color, [1, 0, 0])` | `#(rgb-color 1 0 0)` |
  | `raw("(x11-color 'DarkRed)")` | `#(x11-color 'DarkRed)` |
  | a `Ligeti.Duration` or `Ligeti.Duration.Offset` | `#(ly:make-moment n/d)`, negative offsets included |
  | a `Ligeti.Duration.Multiplier` | an exact rational, `#3/2` or `#2` |
  | a `Ligeti.Pitch` | `#(ly:make-pitch octave step alteration)` in LilyPond's units: octave 0 is the octave of c', the step counts 0–6 from c, and the alteration is in whole tones, so a sharp is `1/2` and a quarter-sharp `1/4` |
- **kind:** persisted-format
- **record:** scheme-value-forms
- **status:** active

### ligeti.scheme.I2 — Plain data nested in a quoted form is not re-quoted
- **scope:** `Ligeti.Scheme.encode/1` for lists, pairs and vectors that contain no evaluated value
- **must:** inside a quoted form:
  - atoms are bare symbols, booleans are `#t`/`#f`, numbers are bare (negatives included), and strings are double-quoted;
  - nested pairs and lists carry no `#'`, and a nested vector is `#(…)`.

  So `[{:a, 1}, {:b, [true, "x"]}] → "#'((a . 1) (b . (#t \"x\")))"`. Lists are encoded as lists whatever their contents, so a repeated key in an alist is kept
- **kind:** persisted-format
- **status:** active

### ligeti.scheme.I3 — Evaluated values inside a list switch it to quasiquote
- **scope:** `Ligeti.Scheme.encode/1` for lists, pairs and vectors that contain a Var, Call, Raw, moment or pitch at any depth
- **must:** encode the outermost such form with `` #` `` instead of `#'`, and write each evaluated value prefixed with `,`. Plain data keeps the I2 rules. So `[{6, var(:FLAT)}, {2, var(:FLAT)}] → "#`((6 . ,FLAT) (2 . ,FLAT))"`, which is the form LilyPond's Notation Reference uses for `keyAlterations`
- **why:** In a quoted list a variable is read as a bare symbol, and `#(` is read as a vector literal, so plain quoting would silently produce the wrong value
- **kind:** persisted-format
- **record:** scheme-quasiquote
- **status:** active

### ligeti.scheme.I4 — Call arguments are encoded for evaluation
- **scope:** the arguments of `Ligeti.Scheme.call/2`
- **must:**
  - numbers, strings and booleans are written as in I2;
  - an atom is a quoted symbol (`'DarkRed`);
  - a list, pair or vector is quoted (or quasiquoted, by I3);
  - a Var is bare;
  - a nested Call is `(f …)`;
  - Raw text is written verbatim.

  So `call(:x11_color, [:DarkRed]) → "#(x11-color 'DarkRed)"`
- **kind:** persisted-format
- **record:** scheme-evaluated-values
- **status:** active

### ligeti.scheme.I5 — Strings are escaped
- **scope:** `Ligeti.Scheme.encode/1` for strings at any depth
- **must:** escape `\` as `\\` and `"` as `\"`, and encode a newline as `\n`. Property: decoding the emitted string literal by Scheme string rules returns the original string
- **kind:** functional
- **status:** active

### ligeti.scheme.I6 — Floats use a shortest round-trip form
- **scope:** `Ligeti.Scheme.encode/1` for floats
- **must:** print the shortest decimal that reads back as the same float (Elixir's `Float.to_string/1`, for example `0.1`, `1.0e-5`), never a locale-dependent or rounded form. A non-finite float cannot arise on the BEAM, so it needs no handling
- **kind:** persisted-format
- **status:** active

### ligeti.scheme.I7 — Symbol names are hyphenated and must be valid
- **scope:** atoms at any depth, and the names given to `var/1` and `call/2`
- **must:** convert every `_` to `-` (`:line_count → line-count`) and leave case unchanged (`:TimeSignature`). After conversion, raise `Ligeti.Error.Scheme` unless the name is non-empty, does not start with `#`, cannot be read as a number, and uses only letters, digits and `! $ % & * + - . / : < = > ? @ ^ ~`. So `:"Vln. I"` and `:"a(b"` raise
- **kind:** functional
- **record:** scheme-symbol-names
- **status:** active

### ligeti.scheme.I8 — Ambiguous and unsupported terms raise
- **scope:** `Ligeti.Scheme.encode/1`, `vector/1`, `call/2`, `raw/1`
- **must:** raise `Ligeti.Error.Scheme`, naming the term, for:
  - `nil`, with a message pointing to `false` or `[]`;
  - a tuple that is not a pair (`{}`, `{a, b, c}`), with a message pointing to `vector/1`;
  - maps, pids, ports, functions and references;
  - `raw/1` with an empty string.

  Raw text holds a Scheme expression without its leading `#`, and is never checked beyond that
- **kind:** functional
- **record:** scheme-rejects-ambiguous
- **status:** active
