---
modules: [Ligeti.Indicators, Ligeti.Indicators.Indicator, Ligeti.Indicators.Override, Ligeti.Indicators.Revert, Ligeti.Indicators.Setting, Ligeti.Indicators.Tweak, Ligeti.Indicators.Markup, Ligeti.Indicators.Literal]
---
# ligeti.indicators

## Purpose

Everything that attaches to nodes: the v1 indicator catalogue, spanners as
paired start/stop indicators, overrides, reverts, `\set` settings, tweaks,
markup, literals and `\tag`s. `Ligeti.Indicators.attach/3` and `detach/2`
return a new node. Every indicator knows its formatter slot (before, opening,
after with sub-slot, or absolute-after), its direction (`nil`, `:up`, `:down`
or `:neutral`), and its LilyPond text. The formatter places that text, and
this component produces it.

### ligeti.indicators.I1 — The v1 catalogue
- **scope:** the catalogue constructor functions on `Ligeti.Indicators` (for example `Indicators.dynamic(:p)` and `Indicators.clef(:treble)`), which return `Ligeti.Indicators.Indicator` structs
- **must:** provide exactly these indicators:
  clef, time signature, key signature, dynamic (including sfz, fp, niente and the other LilyPond dynamics), articulation, fermata, tie, repeat tie, slur, phrasing slur, hairpin, manual beam, metronome/tempo mark, rehearsal mark, bar line, markup, stem tremolo, glissando, ottava, sustain pedal, trill, trill span, pitched trill, arpeggio, harmonic, notehead style, staff change, breath mark, text spanner, melisma/melisma-end, after-grace marker.
  Each constructor raises `Ligeti.Error.Structure` for values LilyPond would reject (an unknown clef or dynamic name, a time signature with a non-power-of-two denominator)
- **kind:** functional
- **record:** indicator-catalogue-v1
- **status:** active

### ligeti.indicators.I2 — Every indicator has a fixed formatter slot
- **scope:** `Ligeti.Indicators.Indicator.slot/1`
- **must:** return the Abjad v3.31 slot for each indicator. `before`: clef, time signature, key signature, metronome mark, ottava, rehearsal mark, staff change, before-literals, overrides, reverts, settings. `opening`: after-grace marker, pitched trill. `after` sub-slots, in order: stem_tremolos, articulations (articulation, dynamic, fermata, arpeggio), markup, spanner_stops, start_beam, stop_beam, spanner_starts (slur, phrasing slur, hairpin, tie, glissando, text span, pedal), trill_spanner_starts, commands (bar line, breath mark), after-literals. `absolute_after`: absolute-after literals
- **kind:** persisted-format
- **record:** abjad-site-order
- **status:** active

### ligeti.indicators.I3 — Directions render as Abjad prefixes
- **scope:** `Ligeti.Indicators.Indicator.lilypond/1` for directed indicators
- **must:** `:up → "^ "`, `:down → "_ "`, `:neutral → "- "`. No direction renders articulations and markup with `"- "` (`- \accent`, `- \markup …`) and dynamics bare (`\p`). Ties render as `~`, `^ ~` or `_ ~`. A directed repeat tie renders its direction on a separate line before `\repeatTie`
- **kind:** persisted-format
- **status:** active

### ligeti.indicators.I4 — Attach and detach are pure and leaf-scoped
- **scope:** `Ligeti.Indicators.attach/3`, `detach/2`, `indicators/1`
- **must:** return a new node and leave the input unchanged. Indicators attach only to leaves. The exceptions are literals and tags, which attach to any node, and overrides and settings, which also attach to contexts (their `\with` lists). Attaching anything else to a non-leaf raises `Ligeti.Error.Structure`. `detach(node, matcher)` removes every indicator matching a struct module or a predicate
- **kind:** functional
- **status:** active

### ligeti.indicators.I5 — Exclusive kinds cannot be doubled on one leaf
- **scope:** `Ligeti.Indicators.attach/3`
- **must:** raise `Ligeti.Error.Structure` when a leaf would hold two of: clef, time signature, key signature, dynamic, metronome mark, ottava, instrument, notehead style. Hairpins are spanner starts, not dynamics, so `\p` plus `\<` on one leaf is fine. Per-notehead styles on a chord are notehead tweaks and don't count against the leaf's notehead style. Repeated non-exclusive indicators (two articulations) are allowed, and so is attaching an identical indicator twice. Duplicates are kept, and the formatter removes duplicate lines per slot
- **kind:** functional
- **record:** exclusive-indicators
- **status:** active

### ligeti.indicators.I6 — Spanners are paired start/stop indicators
- **scope:** slur, phrasing slur, hairpin, manual beam, ottava, text spanner, trill span, sustain pedal
- **must:** each spanner has a start indicator and a stop indicator: `(`/`)`, `\(`/`\)`, `\<` or `\>`/`\!`, `[`/`]`, `\ottava #n`/`\ottava #0`, `\startTextSpan`/`\stopTextSpan`, `\startTrillSpan`/`\stopTrillSpan`, `\sustainOn`/`\sustainOff`. Starts and stops are separate values attached to separate (or the same) leaves. A hairpin may also be ended by a dynamic on a later leaf. Ties and glissandi are one-shot `after` indicators, not paired
- **kind:** persisted-format
- **record:** spanners-as-indicators
- **status:** active

### ligeti.indicators.I7 — Overrides, reverts, settings and tweaks render through the Scheme encoder
- **scope:** `Ligeti.Indicators.Override`, `Ligeti.Indicators.Revert`, `Ligeti.Indicators.Setting`, `Ligeti.Indicators.Tweak`, and their `lilypond/1`
- **must:** an override attached to a leaf renders `\once \override Context.Grob.property = <scheme>` by default, or `\override …` with `once: false`. A revert renders `\revert Context.Grob.property`. A setting renders `\set Context.property = <scheme>` (with `\once` if requested). A tweak renders `\tweak property <scheme>`, with a `Grob.` prefix when a grob is given. The context prefix is omitted when no context is set. Values go through `Ligeti.Scheme.encode/1`. Inside a context's `\with` the same structs render without `\once` and without a context prefix
- **kind:** persisted-format
- **record:** override-structs
- **status:** active

### ligeti.indicators.I8 — Markup is a fixed command tree with per-command overrides
- **scope:** `Ligeti.Indicators.Markup` constructors and `Ligeti.Indicators.Markup.lilypond/1`
- **must:** support strings (escaped automatically) and the commands `bold`, `italic`, `fontsize`, `line`, `column`, `concat`, `hspace`, `vspace`, `raise`, `with_color`, `box`, `circle`, `musicglyph`, plus `raw/1` for verbatim markup. Each command accepts `overrides:` limited to the properties that command reads in LilyPond 2.26, rendered as `\override #'(prop . value)` before the command. An unknown property raises `Ligeti.Error.Structure`
- **kind:** persisted-format
- **record:** markup-command-overrides
- **status:** active

### ligeti.indicators.I9 — Literals attach anywhere at a chosen slot
- **scope:** `Ligeti.Indicators.Literal.new/2`
- **must:** carry verbatim LilyPond text (a string or a list of lines) and a slot (`:before` by default, `:opening`, `:after`, `:closing`, `:absolute_before`, `:absolute_after`). The text is emitted unchanged and is never escaped or validated
- **kind:** functional
- **record:** literal-escape-hatch
- **status:** active

### ligeti.indicators.I10 — Tags wrap a node in LilyPond \tag
- **scope:** `Ligeti.Indicators.tag/2`
- **must:** add one or more tag atoms to any node. The formatter emits `\tag #'name` (one tag) or `\tag #'(a b)` (several, sorted) on the line before the node. Tag names must match `[a-z][a-z0-9-]*`, or the call raises `Ligeti.Error.Structure`
- **kind:** persisted-format
- **record:** fragments-not-stitching
- **status:** active
