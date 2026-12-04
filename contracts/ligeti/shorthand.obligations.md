---
modules: [Ligeti.Shorthand]
---
# ligeti.shorthand

## Purpose

A small, fully specified string notation for building leaves and simple
containers quickly in scripts and tests, for example
`Ligeti.Shorthand.parse("c'4 d'8 [ e'8 ] <c' e' g'>2 ~ <c' e' g'>4 \\tuplet 3/2 { f'8 g'8 a'8 }")`.
It is not a LilyPond parser (record `shorthand-not-parser`). The grammar
below is the whole language.

```
music     := item*
item      := leaf | "{" music "}" | "\tuplet" INT "/" INT "{" music "}" | "~" | "[" | "]" | "(" | ")"
leaf      := (pitch | chord | "r" | "s" | "R") duration multiplier?
chord     := "<" pitch+ ">"
pitch     := english note name with octave marks (c, cs', bqf,, …)
duration  := ("1"|"2"|"4"|"8"|"16"|"32"|"64"|"128"|"256"|"\breve"|"\longa") "."*
multiplier:= "*" INT ("/" INT)?
```

### ligeti.shorthand.I1 — The grammar above is accepted exactly
- **scope:** `Ligeti.Shorthand.parse/1`
- **must:** accept every string the grammar generates (separated by any ASCII whitespace) and return a flat list of nodes for top-level items. `parse_one/1` returns the single top-level node and raises `Ligeti.Error.Parse` when there are zero or several. Pitch names are english only. Durations are mandatory on every leaf, with no LilyPond-style "previous duration" carry-over
- **kind:** functional
- **record:** shorthand-explicit-durations
- **status:** active

### ligeti.shorthand.I2 — Ties, beams and slurs attach to the preceding leaf
- **scope:** `~`, `[`, `]`, `(`, `)` tokens
- **must:** attach a Tie, StartBeam, StopBeam, StartSlur or StopSlur indicator to the nearest preceding leaf, across container boundaries. A token with no preceding leaf raises `Ligeti.Error.Parse`
- **kind:** functional
- **status:** active

### ligeti.shorthand.I3 — Parse errors carry line and column
- **scope:** `Ligeti.Shorthand.parse/1`
- **must:** raise `Ligeti.Error.Parse` with a 1-based `line` and `column` of the first offending character and a message naming what was expected, for example an unclosed `{`, an unknown pitch name, a missing duration, or a non-assignable duration such as `c'5`
- **kind:** functional
- **status:** active

### ligeti.shorthand.I4 — Formatter round trip
- **scope:** `Ligeti.Shorthand.parse/1` with `Ligeti.Formatter.to_string/2`
- **must:** for every tree made only of the constructs in the grammar, parsing the shorthand that generated it and formatting it gives the same result as formatting the tree built through constructors. Property-tested with generated grammar strings
- **kind:** functional
- **status:** active

### ligeti.shorthand.I5 — Degenerate inputs
- **scope:** `Ligeti.Shorthand.parse/1`
- **must:** `parse("")` and whitespace-only strings return `[]`. `{ }` returns an empty container, which the tree allows. `\tuplet 3/2 { }` raises `Ligeti.Error.Parse`, because tuplets need contents
- **kind:** functional
- **status:** active

### ligeti.shorthand.I6 — The ~L sigil is parse/1
- **scope:** `Ligeti.Shorthand.sigil_L/2`
- **must:** `~L"c'4 d'8"` returns exactly what `Ligeti.Shorthand.parse("c'4 d'8")` returns, and raises the same errors. It takes no modifiers, and any modifier raises `Ligeti.Error.Parse`. Being uppercase, it never interpolates
- **kind:** functional
- **record:** prelude-aliases-v1
- **status:** active
