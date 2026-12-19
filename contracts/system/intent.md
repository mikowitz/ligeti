# Ligeti — system intent

## Purpose

Ligeti is an Elixir library for algorithmic music notation. A composer writes
an Elixir script that builds a score as plain data, transforms it with
selections and edits, and formats it as LilyPond source, optionally rendering
it to PDF. Abjad (Python) is prior art: Ligeti keeps its concepts and drops
its ergonomics, its mutable object graph and its parent pointers.

| Rev | Date | Change | Driver |
|---|---|---|---|
| 1 | 2026-12-17 | Initial shape, architecture, API and V1 component list | Design session (Michael) |
| 2 | 2026-12-18 | Signed Offset without grace displacement; assignability; `new!` error message; LilyPond 2.26 facts | `time` design session (Michael) |
| 3 | 2026-12-18 | Pitch shape: scientific octaves, numbering, default spelling, Abjad interval names; transposition never fails | `pitch` design session (Michael) |

## Scope

### In V1

- The notation model: contexts, containers, tuplets, grace containers,
  leaves, note heads, indicators, spanners as start/stop pairs.
- Exact time types: `Duration`, `Offset`, `Multiplier`, `Ratio`.
- Spelled pitches and intervals, with quarter tones.
- Selections, path-based tree edits, wellformedness checking.
- LilyPond formatting, a LilyPond-subset input parser (`~LY`), the LilyPond
  file model, rendering through a real `lilypond` binary.

### Not in V1

- Any backend other than LilyPond (MusicXML, MEI, SVG).
- Pitch-class and serial theory (sets, rows, transforms).
- Rhythm-makers and quantization; these are planned as a separate package.
- Meter rewriting and a `Meter` model.
- A typed markup DSL; markup is a raw LilyPond string.
- Microtones finer than a quarter tone.
- Processes, servers, or any runtime state.

## Environment facts

- Elixir `~> 1.18` (required by Covenant), OTP 27. Pinned in
  `.tool-versions`. Checked by the `elixir-otp-targets` record.
- Hex fetches fail behind Netskope on OTP 28+; dependencies are fetched with
  OTP 27.3. CI is not behind Netskope.
- LilyPond: one pinned stable version, used locally and in CI, and written as
  the default `\version` header. The exact version is chosen when the render
  component is built. Current stable is 2.26.0 (lilypond.org download page,
  checked 2026-12-18).
- LilyPond durations: base values run from `\maxima` (8 whole notes, ancient
  notation only) down to 1024th notes; shorter values only as beamed notes.
  The number of augmentation dots has no documented limit. Source: Notation
  Reference, "Durations" (2.24 and 2.26 agree).
- Covenant `~> 0.2` (dev/test only) for contracts; StreamData for
  properties.

## Architecture

### Package and namespaces

One Hex package, `ligeti`. Each component of the notation model has its own
namespace named for the component, and its files live in the matching
directory: `ligeti.time` is `Ligeti.Time.*` in `lib/ligeti/time/`. The
LilyPond components share `Ligeti.LilyPond.*` (formatting, file model,
parser, rendering), since the backend is their natural grouping. `use Ligeti`
aliases the public modules and imports the `~LY` sigil, nothing else. `Ligeti.format/1`, `Ligeti.show/1` and `Ligeti.check/1`
are called fully qualified.

### The score tree

A score is an immutable tree of plain structs. Nothing knows its parent.

- Every component implements a component protocol owned by `ligeti.tree`
  (its module name is settled when that component is designed).
- Context-sensitive facts (offset, parentage, the next leaf, the enclosing
  measure) are computed by walking from the root, or from a derived score
  index built on demand.
- A **path** is a list of child indexes from the root. Selections return
  lists of `{path, component}` pairs; edits take paths.
- A batch of edits is applied bottom-up (deepest, rightmost first), so the
  paths in a selection stay valid for the whole batch.

### Components of the tree

- **Contexts** are role structs: `Score`, `StaffGroup`, `Staff`, `Voice`.
  Each has a `lilypond_type` (`"RhythmicStaff"`, `"PianoStaff"`, ...), a name,
  a simultaneous flag, a `with` block and children. LilyPond variants within
  a role are configuration, not new structs. Each role has nesting rules.
- **Containers**: `Container` (sequential or simultaneous), `Tuplet` (holds an
  unreduced `Ratio`), `BeforeGraceContainer`, `AfterGraceContainer`.
- **Leaves**: `Note` (one `NoteHead`), `Chord` (many `NoteHead`s), `Rest`,
  `Skip`, `MultimeasureRest`. Each leaf has a written duration and an
  optional `Multiplier`.
- **LilyPond data is first-class**: every component carries overrides,
  settings and literals; leaves, note heads, tuplets and indicators also
  carry tweaks; contexts carry a `with` block.

### Time

- An internal rational module does exact arithmetic.
- `Duration` is a non-negative reduced rational: a length.
- `Offset` is a signed position relative to a reference point the caller
  chooses (by default the start of the score). `Offset ± Duration -> Offset`
  and `difference(Offset, Offset) -> Duration`; no other mixing.
- `Multiplier` is a reduced non-negative rational used for scaling:
  `Duration * Multiplier -> Duration`, and multipliers compose.
- `Ratio` is an unreduced `actual:normal` pair used for notation (a tuplet's
  `6:4`: 6 notes in the time of 4). It has no arithmetic;
  `Ratio.to_multiplier/1` gives `normal/actual`.
- A duration is assignable when it is a single note value, possibly dotted:
  `2^k * (2 - 1/2^dots)` for `-10 <= k <= 3` (1024th note to `\maxima`) and
  any number of dots. `Duration.split/2` breaks other dyadic durations into
  assignable parts to be tied.
- A leaf's logical duration is its written duration, times its multiplier,
  times the multipliers of every enclosing tuplet. Grace leaves have zero
  logical duration; how their timing is expressed is decided by `tree`.

### Pitch

`Ligeti.Pitch` is spelled: a step (`:c` to `:b`), an `Accidental` and a
scientific octave (middle C is C4). An accidental is a rational number of
semitones, a multiple of 1/2 from a double flat to a double sharp, so quarter
tones are ordinary values. The numbered form is derived: semitones from
middle C, an integer for twelve-tone pitches and a float for quarter tones.
`from_number/2` spells a number by a default table (c cs d ef e f fs g af a
bf b, quarter tones on the nearest natural). `Interval` is stored as signed
staff steps and semitones, and named as in Abjad (`+M3`, `-m+6`).
Transposition never fails: by an interval it preserves spelling when the
accidental stays within a double sharp or flat, and otherwise falls back to
the default spelling of the same sound; by a number of semitones it uses the
default spelling.

### Indicators and spanners

- Indicators are structs implementing an open indicator protocol owned by
  `ligeti.indicators` (the context they scope to; whether they start or stop a spanner,
  and the pair key). Users can define their own.
- Spanners are paired start/stop indicators on two leaves (`StartSlur` and
  `StopSlur`), as in LilyPond.
- Ties (`Tie`, `RepeatTie`, `LaissezVibrer`) are attachments, and can attach
  to individual note heads in a chord.
- Time signatures are indicators; measures are derived by selection, never
  containers.
- The V1 catalog: clef, key signature, time signature, metronome mark,
  dynamic, articulation (including ornaments: trill, turn, mordent, prall),
  fermata, raw-string markup, bar line, rehearsal mark, arpeggio, breath,
  glissando, ties, and start/stop pairs for slurs, phrasing slurs, hairpins,
  beams, text spans, trill spans, sustain/sostenuto/una corda pedals and
  ottava. `LilyPondLiteral` is the escape hatch, and is itself an indicator.

### Formatting and rendering

- The `Ligeti.LilyPond.Format` protocol returns `{site, string}` pairs. The
  sites are `:before`, `:after`, `:opening`, `:closing`, `:post_event` and
  `:markup`; the formatter places each string by its site.
- `Ligeti.LilyPond.File` holds the version, includes, and header, paper,
  layout and score blocks. Blocks hold key/value pairs and literals.
  Formatting a bare score wraps it in a default file.
- `Ligeti.LilyPond.render(file, path)` writes to an explicit path and calls
  the configured `lilypond` binary. `Ligeti.show/1` renders to
  `System.tmp_dir!()` and opens the PDF.

### Input

`~LY"..."` parses a LilyPond subset into components: notes, rests, skips,
chords, durations with dots, duration carry-over (`c'4 d' e'` is three
quarters), ties, tuplets, `{ }` and `<< >>`. Articulations, dynamics and
markup are not part of the subset.

## Cross-cutting invariants

These hold for every component. Each becomes an obligation with a contract
test when the component it constrains is built.

- **Pure data.** No public function starts a process, uses ETS or holds
  state between calls. A score is a value: equal inputs give equal outputs.
- **Deterministic formatting.** Formatting the same score twice gives
  byte-identical output.
- **Errors.** Functions that parse or validate outside input come as a pair:
  `new/...` returning `{:ok, value} | {:error, reason}`, and `new!/...`
  raising `ArgumentError` with the message
  `"cannot build <Module>, reason: <reason>"` (as `Date.new!/3` does). A
  wrong argument type is a programmer error: it fails a guard with
  `FunctionClauseError`. Pure operations on valid values return bare values.
- **Wellformedness is opt-in.** `Ligeti.check/1` returns a list of
  violations and never raises. `format/1` warns on a malformed score but
  still formats it; `render/2` with `strict: true` refuses one.
- **Selections are lists.** Every selection is a plain list of
  `{path, component}` pairs that `Enum` can work on.

## Testing conventions

Contract tests are property-first and must be obvious on first read: the
generator, the input and the expected relationship are visible in the test
body, without layers of helpers or meta-generators. The full rules, the
contract test layout and the four test layers are in `contracts/README.md`
under "Ligeti conventions".

## V1 components

Component ids are `ligeti.<name>`. Built in this order:

| # | Component | Owns | Form |
|---|---|---|---|
| 1 | `rational` | Internal exact rational arithmetic | light |
| 2 | `time` | `Duration`, `Offset`, `Multiplier`, `Ratio`; assignability; splitting durations into assignable parts | light |
| 3 | `pitch` | `Pitch`, `Accidental`, `Interval`; spelled transposition | light |
| 4 | `indicators` | `Indicator` protocol and the V1 catalog | light |
| 5 | `leaves` | `Note`, `Chord`, `NoteHead`, `Rest`, `Skip`, `MultimeasureRest`; attach/detach, tweaks, overrides, settings, literals, multiplier | light |
| 6 | `containers` | `Container`, `Tuplet`, `BeforeGraceContainer`, `AfterGraceContainer` | light |
| 7 | `contexts` | `Score`, `StaffGroup`, `Staff`, `Voice`; `lilypond_type`, `with` block, nesting rules | light |
| 8 | `tree` | `Component` protocol, paths, replace/update in bottom-up batches, the duration formula, offsets, the score index | heavy |
| 12 | `lilypond_format` | `Format` protocol, format sites, Scheme value formatting, deterministic indentation | heavy |
| 13 | `lilypond_file` | `File` and its blocks | light |
| 14 | `lilypond_parser` | The `~LY` subset parser; `parse(format(x)) == x` | light |
| 9 | `select` | Selections with the `grace: :include \| :exclude \| :only` filter (default `:include`) | heavy |
| 10 | `mutate` | replace, delete, insert_before/after, wrap/unwrap, split, fuse, transpose | light |
| 11 | `wellformedness` | `check/1`: unmatched or overlapping pairs, nesting, glissando targets, tuplets, empty containers | light |
| 15 | `render` | `render/2`, `show/1`, the `lilypond` binary configuration, `strict:` | light |
| 16 | `ligeti` | `use Ligeti`, `Ligeti.format/1`, `show/1`, `check/1` | light |

Rows are in build order; the number is the component's id in the design
session. The formatter and parser come before selections and edits so that
output is visible early and later tests can build fixtures with `~LY`.

### V1 selections

`components(type)`, `leaves`, `notes`, `chords`, `rests`, `pitched_leaves`,
`logical_ties`, `runs`, `by_measure`, `by_voice`, `tuplets`,
`filter_by_offset`, `filter_by_duration`.

## Undecided

Out of scope for the design session and still open: license, CI provider,
Hex publishing, repository setup.
