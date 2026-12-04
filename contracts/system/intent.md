# ligeti — system intent

## Purpose

Ligeti is an Elixir library for algorithmic composition. It builds
immutable, deeply nested score trees that mirror LilyPond's contexts and
renders them as deterministic, human-readable LilyPond 2.26 source. It is for
composer-programmers working in scripts and notebooks. It does not produce
sound, MIDI or MusicXML, it does not parse arbitrary LilyPond, and it ships no
pitch-generation algorithms. Composition logic stays in the composer's own
Elixir. Ligeti provides the notation-aware machinery that is hard to get
right outside the library: durations, tuplets, meter, rhythm-makers,
selection and mutation.

## Scope

In v1.0:

- An immutable score tree: `Score > StaffGroup > Staff > Voice > (Container | Tuplet | simultaneous Container) > Leaf`, plus `Lyrics` contexts, mirroring LilyPond contexts (record `lilypond-context-mirror`).
- Rational durations, quarter-tone pitches, drum pitches, intervals, transposition and respelling.
- Indicators (attachments) from the v1 catalogue, spanners modelled as start/stop indicators, overrides, `\set`, `\tweak`, markup, literals and `\tag`.
- Instruments with names, default clef, staff shape and transposition.
- Selection through `Access` functions, and path-based structural mutation.
- Meter, measure grouping and meter rewriting.
- `make_leaves` and six rhythm-makers: note, talea, even_division, tuplet, accelerando and incised.
- A leaf shorthand parser.
- Wellformedness checking.
- A deterministic `.ly` formatter, including score fragments for multi-file pieces.
- A LilyPond file model.
- A wrapper around the locally installed `lilypond` binary, which also produces the documentation images.

## Non-goals

These are out of v1.0 and recorded in `system/decisions.yml`:

- Sound, MIDI, MusicXML or any playback (record `ly-only-output`).
- Parsing arbitrary LilyPond input. Only the leaf shorthand is parsed (record `shorthand-not-parser`).
- Pitch-generation toolkits: Markov chains, serial rows, pitch-class set theory (record `core-plus-rhythm-makers`).
- `\book`, `\bookpart`, multiple scores per file, and `\midi` (record `one-score-per-file`).
- Chord symbols, figured bass, tablature, and Ekmelos/HEJI microtonal glyphs (record `indicator-catalogue-v1`).
- Microtones finer than a quarter-tone (record `quarter-tones-only`).
- Instrument playable ranges, and Abjad-style score templates (record `instruments-without-ranges`).
- A structured DSL for defining custom contexts (record `custom-context-types`).
- Abjad-style `%!` comment tags and `% SITE:` comments (record `no-site-comments`).
- Tooling that stitches movements together: generating `segments.ily`, rebasing bar numbers, part books (record `fragments-not-stitching`).
- Livebook/Kino integration, which ships later as `ligeti_kino` (record `kino-separate-package`).
- Byte-compatibility with Abjad (record `abjad-style-reference`).

## Environment facts

- LilyPond **2.26.x** is the only supported target. Every emitted file and fragment is valid 2.26 input (record `lilypond-2-26-only`). This is checked by compiling the golden corpus with LilyPond 2.26 in CI.
- Elixir `~> 1.20`, as declared in `mix.exs`.
- There are no runtime dependencies beyond Elixir/OTP. `covenant`, `stream_data` and `ex_doc` are dev/test only.
- The `lilypond` binary is needed only by `ligeti.compiler`, by integration-tagged tests, and by the doc-image task.

## Cross-cutting invariants

- **Immutability.** No public function mutates its input. Every transform returns a new value (record `immutable-tree-paths`).
- **Determinism.** The same tree and options always produce byte-identical `.ly` output, regardless of attach order, map ordering or the BEAM run (record `abjad-site-order`).
- **Error convention.** Constructors and transforms raise on invalid input, using `Ligeti.Error.Duration`, `Ligeti.Error.Pitch`, `Ligeti.Error.Structure`, `Ligeti.Error.Parse`, `Ligeti.Error.Scheme` or `Ligeti.Error.Compiler`. Only the compiler returns `{:ok, _}` / `{:error, _}`. Wellformedness returns a list of violations, and rendering raises `Ligeti.Error.Wellformedness` (record `raise-on-invalid-input`).
- **Plain values for time.** Every public function that takes a Duration, Offset or Multiplier also accepts an integer or an `{n, d}` tuple, and converts it with that type's `new/1`. A Ratio parameter accepts `{n, d}` (record `plain-time-values`). Every public function that takes a pitch also accepts an english name string or a pitch number, and one that takes a drum pitch accepts its atom (record `plain-pitch-values`).
- **Composer first.** When ergonomics for composer-programmers conflict with API minimalism for tool builders, composers win (record `composer-first`).

## Components

Each component has its own obligations file in `contracts/ligeti/`.

| Component | Owns |
|---|---|
| `ligeti.duration` | the four time types (Duration, Offset, Multiplier, Ratio), assignability, dots, tuplet ratios |
| `ligeti.pitch` | named/numbered pitches, pitch classes, intervals, quarter-tones, spelling, note-name tables, drum pitches |
| `ligeti.scheme` | Elixir to LilyPond Scheme value encoding |
| `ligeti.tree` | node structs, constructors, containment rules, durations of nodes |
| `ligeti.indicators` | indicator catalogue, attach/detach, spanners, overrides/settings/tweaks, markup, literals, tags |
| `ligeti.formatter` | tree to `.ly` text, fragments, measure comments |
| `ligeti.lilypond_file` | version, language, includes, header, paper, layout, the single score |
| `ligeti.compiler` | running `lilypond`, warning parsing, doc-image task |
| `ligeti.shorthand` | the leaf/container string parser |
| `ligeti.select` | `Access`-function selectors and path extraction |
| `ligeti.mutate` | structural transforms over paths |
| `ligeti.wellformedness` | whole-tree checks |
| `ligeti.meter` | meters, beat hierarchies, measure grouping, meter rewriting |
| `ligeti.rhythm` | `make_leaves`, rhythm-makers, masks, post-processing |
| `ligeti.instruments` | instrument catalogue, instrument indicators, written/sounding transposition |
| `ligeti.prelude` | the top-level `Ligeti` module and `use Ligeti` aliases |
| `ligeti.error` | every exception ligeti raises, one module per kind |

## Milestones

Each milestone ends with a covenant fire drill: delete one component and
regenerate it with `mix covenant.regen` (record `milestone-plan`).

1. **M1 Foundations:** duration, pitch, scheme, error, and the first prelude aliases. The prelude grows with each later milestone.
2. **M2 Notation:** tree, indicators, formatter, lilypond_file, compiler. Exit: corpus piece 1 (chorale).
3. **M3 Editing:** shorthand, select, mutate, wellformedness. The measure-based wellformedness rules land with M4, because they need `ligeti.meter`.
4. **M4 Time:** meter, rhythm (all six makers). Exit: corpus pieces 2 and 3.
5. **M5 Breadth:** the rest of the indicator catalogue, percussion, quarter-tone and proportional notation, fragments and tags, instruments, doc images. Exit: corpus pieces 4 to 6.

## Definition of done for v1.0

v1.0 is done when all six golden-corpus pieces meet the requirements below (record `golden-corpus`):

1. A chorale: SATB on two staves, with a key signature, fermatas, and two verses of lyrics.
2. A polymetric piano étude: `\enablePerStaffTiming`, a different meter in each hand, and meter rewriting.
3. A nested-tuplet passage: talea and tuplet rhythm-maker output three levels deep, with hairpins, slurs and grace notes.
4. A quarter-tone string trio fragment: proportional notation, glissandi, harmonics, overrides and tweaks.
5. A percussion trio: DrumStaff, RhythmicStaff, and a one-line staff with a custom line count.
6. A two-movement piece in the ersilia style: fragments, a global skip context, custom context types, `\tag`, and measure comments. It is stitched together by a hand-written top-level file.

Each piece must:

- be built only through the public API;
- match its committed golden `.ly` byte for byte;
- compile with LilyPond 2.26 in CI with zero warnings.

## After v1

Ideas that are deliberately out of v1 but expected to come:

- A duration-generation parser: a compact notation that produces durations and rhythms, so users rarely write durations by hand (Michael, 2026-12-04). This is separate from the leaf shorthand, which stays explicit (record `shorthand-explicit-durations`).
- Tooling to stitch multi-movement pieces together (record `fragments-not-stitching`).
- `ligeti_kino` for Livebook (record `kino-separate-package`).
- Instrument ranges (record `instruments-without-ranges`).

## Versioning

- SemVer from 1.0. Before 1.0, anything may change.
- After 1.0, any byte change to emitted `.ly` for an unchanged tree is a minor release. It needs a changelog entry and a decision record that supersedes the formatter record it changes.
- Breaking the public API is a major release.
- The default `use Ligeti` alias list is frozen at 1.0. A new alias is opt-in through `only:` until the next major release (record `prelude-aliases-v1`).
- License: MIT (record `semver-and-license`).
