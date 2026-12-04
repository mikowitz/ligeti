---
modules: [Ligeti.Formatter]
---
# ligeti.formatter

## Purpose

Turns a score tree into LilyPond source text. The output is a persisted
format: byte-stable for a given tree and options, readable like hand-written
LilyPond, and laid out like modern Abjad (v3.31). Each indicator sits on its
own line, but every opening bracket goes on the same line as whatever
declares it. `Ligeti.Formatter.to_string/2` formats any node.
`Ligeti.Formatter.fragment/2` formats a Score as an includable fragment.
Measure comments can be turned on. Rendering first rewrites meter (unless
`rewrite_meter: false`), then checks wellformedness (unless `check: false`).

The worked examples below are part of the contract, and the contract tests
pin them as literals.

```lilypond
\context Staff = "Violin_Staff" \with {
    \consists Duration_line_engraver
    \override StaffSymbol.line-count = #1
} {
    \context Voice = "Violin_Voice" {
        \clef "treble"
        c'8
        - \accent
        \p
        (
        \<
        \tweak edge-height #'(0.7 . 0)
        \tuplet 3/2 {
            d'16
            ef'16
            fqs'16
            )
        }
        \grace {
            g'16
        }
        \afterGrace
        <c' e' g'>4
        \f
        ~
        {
            a'16
        }
    }
}
```

### ligeti.formatter.I1 — Four-space indentation, LF line endings, trailing newline
- **scope:** `Ligeti.Formatter.to_string/2`, `fragment/2`
- **must:** indent each nesting level by exactly four spaces, never tabs. Separate lines with `\n` only. Leave no trailing whitespace on any line. End the output with exactly one `\n`
- **kind:** persisted-format
- **record:** abjad-site-order
- **status:** active

### ligeti.formatter.I2 — Opening brackets share the line of whatever declares them
- **scope:** context, container, tuplet and grace formatting
- **must:** emit `\context <Type> = "<name>" {` for a named context, `\new <Type> {` for an unnamed one, `<<` instead of `{` for simultaneous music, `\tuplet n/d {`, and `\grace {`, `\acciaccatura {`, `\appoggiatura {`. A bare container with no declaration opens with `{` on its own line. This includes the after-grace body, which follows the main leaf and its after-slot lines. Every closing `}` or `>>` sits on its own line at the opener's indentation
- **kind:** persisted-format
- **record:** brackets-on-declaration-line
- **status:** active

### ligeti.formatter.I3 — \with blocks
- **scope:** context formatting
- **must:** when any of a context's `remove`, `consists`, `overrides` or `settings` lists is non-empty, emit `<declaration> \with {`, then one indented line per item in that list order (each list's items in stored order), then `} {` (or `} <<`). When all four are empty, emit no `\with`
- **kind:** persisted-format
- **record:** brackets-on-declaration-line
- **status:** active

### ligeti.formatter.I4 — Leaf lines follow Abjad's slot order
- **scope:** leaf formatting
- **must:** emit, each item on its own line at the leaf's indentation:
  absolute_before literals; the before-grace container; before-slot lines (commands such as clef, time, key, before-literals; then reverts; then overrides; then settings); opening-slot lines (`\afterGrace`, `\pitchedTrill`); the leaf body (`c'4`, `<c' e'>4`, `r4`, `s1 * 5/8`, `R1 * 3/4`); after-slot lines by sub-slot (stem_tremolos, articulations, markup, spanner_stops, start_beam, stop_beam, spanner_starts, trill_spanner_starts, commands, after-literals); the after-grace body; absolute_after literals
- **kind:** persisted-format
- **record:** abjad-site-order
- **status:** active

### ligeti.formatter.I5 — Within a slot, lines are sorted and deduplicated
- **scope:** leaf and context formatting
- **must:** sort the lines of each slot or sub-slot by byte order and drop exact duplicates, so attach order never changes the output (`- \accent` comes before `\p`, and `(` before `\<`). Property: any permutation of a leaf's indicators formats identically
- **kind:** persisted-format
- **record:** abjad-site-order
- **status:** active

### ligeti.formatter.I6 — Leaf bodies
- **scope:** leaf body formatting
- **must:** write the pitch name in the output language, then the duration token (`Ligeti.Duration.lilypond_token/1`), then ` * n/d` when the multiplier is not 1 (` * n` when the denominator is 1). Chords are `<p1 p2 …>dur`. A chord with tweaked noteheads switches to multi-line form: `<` on its own line, then each notehead's tweak lines followed by its pitch, indented one level, then `>dur`. Rests are `r`, skips `s`, multi-measure rests `R`. A note on a drum staff writes its drum name
- **kind:** persisted-format
- **status:** active

### ligeti.formatter.I7 — Tuplet tweaks and tags precede their node
- **scope:** tuplet and tagged-node formatting
- **must:** emit a tuplet's tweaks, sorted, each on its own line, directly before `\tuplet n/d {`. Emit a node's `\tag` line before everything else that belongs to the node
- **kind:** persisted-format
- **status:** active

### ligeti.formatter.I8 — Lyrics and drum contexts
- **scope:** Lyrics and DrumStaff formatting
- **must:** emit a Lyrics context as `\context Lyrics = "<name>" \lyricsto "<voice>" {` (or `\new Lyrics \lyricsto …`), with one syllable per line followed by ` --` or ` __` when it has a hyphen or extender, and `_` for a skip. Wrap a DrumStaff's or DrumVoice's music in `\drummode {` on the declaration line: `\new DrumStaff \drummode {`
- **kind:** persisted-format
- **status:** active

### ligeti.formatter.I9 — Fragments omit the file envelope
- **scope:** `Ligeti.Formatter.fragment/2`
- **must:** emit only the Score context and its contents, starting with its declaration line at indentation 0: no `\version`, `\language`, `\include`, `\header`, `\layout`, `\paper` or `\score {` wrapper. Raise `Ligeti.Error.Structure` if the root is not a Score. The text must be valid when `\include`d inside a top-level `\score { { … } }`
- **kind:** persisted-format
- **record:** fragments-not-stitching
- **status:** active

### ligeti.formatter.I10 — Opt-in measure comments
- **scope:** the `measure_comments: true` option of `to_string/2` and `fragment/2`
- **must:** when enabled, emit `% [<Voice name>] Measure <n>` (or `% Measure <n>` for an unnamed voice) as the first line of the first leaf of each measure, with measures numbered from 1 by `Ligeti.Meter.measures/1`. When disabled (the default), emit no comments at all and never call the meter component
- **kind:** persisted-format
- **record:** measure-comment-format
- **status:** active

### ligeti.formatter.I11 — Output is deterministic
- **scope:** `to_string/2`, `fragment/2`
- **must:** produce byte-identical output for `==` trees and equal options, across calls, processes and nodes. Property: `to_string(t) == to_string(:erlang.binary_to_term(:erlang.term_to_binary(t)))`
- **kind:** non-functional
- **status:** active

### ligeti.formatter.I12 — Render pipeline: rewrite meter, check, then format
- **scope:** the `rewrite_meter:` and `check:` options of `to_string/2` and `fragment/2`
- **must:** by default, (1) rewrite every staff with `Ligeti.Meter.rewrite/2` against its resolved meter, then (2) call `Ligeti.Wellformedness.check/1` on the rewritten tree and raise `Ligeti.Error.Wellformedness` carrying all violations, then (3) format the rewritten tree. Nothing is emitted before step 2 passes. `rewrite_meter: false` skips step 1, and `check: false` skips step 2. The caller's tree is never changed: rewriting affects only the output
- **kind:** ordering
- **status:** active
