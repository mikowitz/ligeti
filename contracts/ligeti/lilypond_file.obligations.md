---
modules: [Ligeti.LilypondFile]
---
# ligeti.lilypond_file

## Purpose

The top-level document: `\version`, `\language`, `\include`s, `\header`,
`\paper`, `\layout` and exactly one score. It turns the score-level options
(polymeter, proportional notation) into `\layout` settings, and can write
itself to disk. Its text form is a persisted format, like the formatter's.

```lilypond
\version "2.26.0"
\language "english"

\include "stylesheet.ily"

\header {
    title = #"Étude"
}

\layout {
    \enablePerStaffTiming
    \context {
        \Score
        proportionalNotationDuration = #(ly:make-moment 1/16)
    }
}

\score {
    \new Score <<
        …
    >>
}
```

### ligeti.lilypond_file.I1 — Exactly one score
- **scope:** `Ligeti.LilypondFile.new/1,2`
- **must:** require a `Ligeti.Tree.Score` as the score. Anything else, including nil, raises `Ligeti.Error.Structure`. There is no `\book`, `\bookpart`, second score or `\midi`
- **kind:** functional
- **record:** one-score-per-file
- **status:** active

### ligeti.lilypond_file.I2 — Fixed block order and spacing
- **scope:** `Ligeti.LilypondFile.to_string/2`
- **must:** emit, in this order: `\version "2.26.0"`, then `\language "<lang>"`, then includes (one `\include "<path>"` per line, in given order), then `\header { … }`, `\paper { … }`, `\layout { … }`, then `\score { … }`. Blocks are separated by exactly one blank line, empty blocks are omitted entirely, and the output ends with one `\n`. The score is formatted by `ligeti.formatter` at indentation level 1 inside `\score {`
- **kind:** persisted-format
- **record:** file-block-order
- **status:** active

### ligeti.lilypond_file.I3 — Language defaults to english
- **scope:** the `language:` option
- **must:** default to `"english"` and accept `"nederlands"`. Any other value raises `Ligeti.Error.Structure`. Every pitch in the score is written in the chosen language
- **kind:** functional
- **record:** english-default-language
- **status:** active

### ligeti.lilypond_file.I4 — Score options become \layout settings
- **scope:** `Ligeti.LilypondFile.to_string/2` with a score built with `polymetric: true` and/or `proportional_notation:`
- **must:** emit `\enablePerStaffTiming` as the first line of `\layout` when polymetric. Emit `\context { \Score proportionalNotationDuration = <scheme moment> }` (in the multi-line form shown above) when proportional notation is set. User layout content follows these generated lines
- **kind:** persisted-format
- **record:** polymeter-per-staff-timing
- **status:** active

### ligeti.lilypond_file.I5 — Header, paper and layout take structured fields or raw text
- **scope:** the `header:`, `paper:` and `layout:` options
- **must:** accept a keyword list (`title: "x"` renders `title = #"x"`, with the value through `Ligeti.Scheme.encode/1` and markup values rendered as markup), a list of raw strings emitted verbatim one per line, or both. Structured fields come first, in given order. A field name that isn't a valid LilyPond identifier raises `Ligeti.Error.Structure`
- **kind:** persisted-format
- **record:** literal-escape-hatch
- **status:** active

### ligeti.lilypond_file.I6 — Writing to disk
- **scope:** `Ligeti.LilypondFile.write/2`
- **must:** write `to_string/2`'s exact bytes, UTF-8 encoded, to the given path. Create missing parent directories. Return `:ok`, or raise `File.Error`
- **kind:** functional
- **status:** active
