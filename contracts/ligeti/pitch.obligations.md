---
modules:
  - Ligeti.Pitch
  - Ligeti.Pitch.Accidental
  - Ligeti.Pitch.Interval
  - Inspect.Ligeti.Pitch
  - Inspect.Ligeti.Pitch.Accidental
  - Inspect.Ligeti.Pitch.Interval
  - String.Chars.Ligeti.Pitch
  - String.Chars.Ligeti.Pitch.Accidental
  - String.Chars.Ligeti.Pitch.Interval
---

# ligeti.pitch

## Purpose

Spelled pitches and intervals, with quarter tones. A **Pitch** is a step
(`:c :d :e :f :g :a :b`), an **Accidental** and a scientific **Octave**
(middle C is C4; the octave follows the step, so B♯3 sounds like C4). An
accidental is a number of semitones, a multiple of ½ from −2 to +2. An
**Interval** is a signed number of staff steps and a signed number of
semitones, read as a quality and a number in Abjad's naming (`+M3`, `-m+6`).
`Ligeti.Pitch` is the pitch struct itself; `Accidental` and `Interval` live
under it. Terms are defined in `GLOSSARY.md`.

Numbered forms are derived: `Pitch.number/1` counts semitones from middle C
(0), and it and every other semitone reader return an integer for a
twelve-tone value and a float for a quarter tone. Every x.5 is an exact
binary float. Struct fields stay exact integers.

The default spelling of a number, used by `from_number/2` and by every
respelled transposition, is, for the numbers 0 to 11.5 in octave 4:

| 0 | 0.5 | 1 | 1.5 | 2 | 2.5 | 3 | 3.5 | 4 | 4.5 | 5 | 5.5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| c | cqs | cs | dqf | d | dqs | ef | eqf | e | eqs | f | fqs |

| 6 | 6.5 | 7 | 7.5 | 8 | 8.5 | 9 | 9.5 | 10 | 10.5 | 11 | 11.5 |
|---|---|---|---|---|---|---|---|---|---|---|---|
| fs | gqf | g | gqs | af | aqf | a | aqs | bf | bqf | b | bqs |

and the same in every other octave (−0.5 is B3 quarter-sharp).

Interval qualities are measured against the reference for the number:
perfect for unisons, fourths, fifths and their octaves, major for the rest
(minor is one semitone less). A quarter-tone interval has the quality of the
twelve-tone interval half a semitone smaller in size, marked `+`. The
direction is the sign of the staff steps, or, for a unison, the sign of the
semitones.

This component does not parse or write LilyPond note names, does not respell
by key or context, and has no pitch classes, sets or rows. String input exists
only for interval names, which are this component's own vocabulary.

Every `new!` and `from_number!` raises `ArgumentError` with the message
`"cannot build <Module>, reason: <reason>"` (record `new-bang-error-message`
in `contracts/system/decisions.yml`).

Contract tests live in `test/contract/ligeti/pitch/`, one file per group
below. Every group includes degenerate inputs: naturals, double and
three-quarter accidentals, unisons, descending and compound intervals,
negative octaves and octaves far from middle C.

## Accidental

Tests: `accidental_test.exs`

### ligeti.pitch.I1 — new builds an accidental from semitones
- **scope:** `Ligeti.Pitch.Accidental.new/1`, `new/2`, `new!/1`, `new!/2`, every integer `n` and nonzero integer `d` with `n/d` a multiple of 1/2 in [−2, 2], and every integer or float `x` that is a multiple of 0.5 in [−2, 2]
- **must:** return `{:ok, accidental}` from `new(n, d)` with `accidental.num * d == n * accidental.den`, `accidental.den > 0` and `Integer.gcd(accidental.num, accidental.den) == 1`; `new(x) == new(round(2 * x), 2)`; `new!` returns the same accidental unwrapped
- **kind:** functional
- **record:** accidental-quarter-tones
- **status:** active

### ligeti.pitch.I2 — The nine accidentals have names
- **scope:** `Ligeti.Pitch.Accidental.new/1`, `new!/1`, `name/1`, `semitones/1`
- **must:** build `:double_flat` (−2), `:three_quarters_flat` (−3/2), `:flat` (−1), `:quarter_flat` (−1/2), `:natural` (0), `:quarter_sharp` (1/2), `:sharp` (1), `:three_quarters_sharp` (3/2) and `:double_sharp` (2) from their names, equal to the same accidental built from semitones; `name/1` returns the name of any accidental; `semitones/1` returns an integer for a whole number of semitones and a float otherwise
- **kind:** functional
- **record:** accidental-quarter-tones
- **status:** active

### ligeti.pitch.I3 — Invalid accidentals are rejected
- **scope:** `Ligeti.Pitch.Accidental.new/1`, `new/2`, `new!/1`, `new!/2`
- **must:** return, checked in this order, `{:error, :zero_denominator}` for a zero denominator, `{:error, :not_quarter_tone}` for a value that is not a multiple of 1/2 (1/3, 0.3), and `{:error, :out_of_range}` for a value outside [−2, 2]; `{:error, :unknown_accidental}` for an atom that is not one of the nine names; `new!` raises `ArgumentError` with message `"cannot build Ligeti.Pitch.Accidental, reason: <reason>"`; a string, or a non-integer in `new/2`, raises `FunctionClauseError`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

## Pitch

Tests: `pitch_test.exs`

### ligeti.pitch.I4 — new builds a spelled pitch
- **scope:** `Ligeti.Pitch.new/2`, `new/3`, `new!/2`, `new!/3`, every step, accidental and integer octave
- **must:** return `{:ok, pitch}` with `pitch.step`, `pitch.octave` as given and `pitch.accidental` an `Accidental`, whether the accidental is given by name or as an `Accidental`; `new(step, octave) == new(step, :natural, octave)`; `new!` returns the same pitch unwrapped; octaves are unbounded
- **kind:** functional
- **record:** pitch-fields
- **status:** active

### ligeti.pitch.I5 — Invalid pitches are rejected
- **scope:** `Ligeti.Pitch.new/2`, `new/3`, `new!/2`, `new!/3`
- **must:** return `{:error, :unknown_step}` for an atom that is not a step (checked first) and `{:error, :unknown_accidental}` for an atom that is not an accidental name; `new!` raises `ArgumentError` with message `"cannot build Ligeti.Pitch, reason: <reason>"`; a non-atom step, a number as accidental or a non-integer octave raises `FunctionClauseError`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

## Numbering

Tests: `numbering_test.exs`

### ligeti.pitch.I6 — number counts semitones from middle C
- **scope:** `Ligeti.Pitch.number/1`, every pitch
- **must:** return `12 * (octave - 4) + natural + semitones(accidental)`, where `natural` is 0, 2, 4, 5, 7, 9, 11 for C to B; an integer when the accidental is whole, a float otherwise; so C4 is 0, B♯3 is 0 and C♭4 is −1
- **kind:** functional
- **record:** pitch-number-middle-c
- **status:** active

### ligeti.pitch.I7 — from_number spells a number by the default table
- **scope:** `Ligeti.Pitch.from_number/1`, `from_number/2`, `from_number!/1`, `from_number!/2`, every integer and every float that is a multiple of 0.5
- **must:** return the pitch in the default table above, in octave `4 + floor(n / 12)`, so `number(from_number!(n)) == n`; `from_number(n, []) == from_number(n)`; return `{:error, :not_quarter_tone}` for any other float, and `from_number!` raises `ArgumentError` with message `"cannot build Ligeti.Pitch, reason: :not_quarter_tone"`; a non-number raises `FunctionClauseError`
- **kind:** functional
- **record:** default-spelling
- **status:** active

### ligeti.pitch.I8 — from_number can spell with sharps or flats
- **scope:** `Ligeti.Pitch.from_number/2`, `from_number!/2` with `accidentals: :sharps` or `accidentals: :flats`
- **must:** return a pitch with `number(pitch) == n`; with `:sharps` its accidental is natural, quarter sharp, sharp or three-quarters sharp; with `:flats` natural, quarter flat, flat or three-quarters flat (so 11.5 with `:flats` is C5 quarter-flat)
- **kind:** functional
- **record:** default-spelling
- **status:** active

### ligeti.pitch.I9 — enharmonic? compares sound
- **scope:** `Ligeti.Pitch.enharmonic?/2`, every pair of pitches
- **must:** return true exactly when `number(a) == number(b)`; B♯3 and C4 are enharmonic and not equal
- **kind:** functional
- **status:** active

## Interval

Tests: `interval_test.exs`

### ligeti.pitch.I10 — new builds an interval from its name
- **scope:** `Ligeti.Pitch.Interval.new/1`, `new!/1`, every string matching `[+-]? (P|M|m|A+|d+) [+~]? number`
- **must:** return the interval whose staff steps are `direction * (number - 1)` and whose semitones are `direction * size`, where `size` is the reference size for the quality and number, plus 1/2 for `+` and minus 1/2 for `~`; a missing sign means up; the struct has the integer field `steps` and canonical `num`/`den` for the semitones; so `"M3"` is 2 steps and 4 semitones, `"-m6"` is −5 and −8, `"+P+4"` is 3 and 11/2, `"M~3" == "m+3"` and `"-P1" == "P1"`
- **kind:** functional
- **record:** interval-names
- **status:** active

### ligeti.pitch.I11 — new builds a twelve-tone interval from a quality and number
- **scope:** `Ligeti.Pitch.Interval.new/2`, `new!/2`, qualities `:perfect`, `:major`, `:minor`, `:augmented`, `:diminished`, `{:augmented, n}` and `{:diminished, n}` with `n >= 1`, and every nonzero integer number
- **must:** return the interval equal to the one named by the same quality and number (`new!(:minor, -6) == new!("-m6")`, `new!({:augmented, 2}, 4) == new!("+AA4")`); `:augmented` is `{:augmented, 1}` and `:diminished` is `{:diminished, 1}`; a negative number means down
- **kind:** functional
- **record:** interval-constructors
- **status:** active

### ligeti.pitch.I12 — Invalid intervals are rejected
- **scope:** `Ligeti.Pitch.Interval.new/1`, `new/2`, `new!/1`, `new!/2`
- **must:** return `{:error, :invalid_name}` for a string outside the name grammar (including `"M3+"`); `{:error, :zero_number}` for a number of 0 (checked before the quality); `{:error, :invalid_quality}` for a quality the number cannot have (`P3`, `M5`, `m1`, any diminished unison, `{:augmented, 0}`); `new!` raises `ArgumentError` with message `"cannot build Ligeti.Pitch.Interval, reason: <reason>"`; any other argument type raises `FunctionClauseError`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

### ligeti.pitch.I13 — Quality and number are read back from steps and semitones
- **scope:** `Ligeti.Pitch.Interval.steps/1`, `number/1`, `semitones/1`, `quality/1`, `quarter_tone?/1`, every interval
- **must:** `number(i)` is `sign * (abs(steps) + 1)`, with the sign of the semitones for a unison (and 1 for the perfect unison); `semitones/1` is an integer exactly when `quarter_tone?/1` is false, and a float otherwise; `quality/1` is never nil; for a twelve-tone interval `new!(quality(i), number(i)) == i`; for a quarter-tone interval `semitones(i)` is `semitones(new!(quality(i), number(i)))` plus 1/2 in the interval's direction
- **kind:** functional
- **record:** interval-steps-and-semitones
- **status:** active

### ligeti.pitch.I14 — add and negate work on steps and semitones
- **scope:** `Ligeti.Pitch.Interval.add/2`, `negate/1`, every pair of intervals
- **must:** `add` sums steps and semitones separately and `negate` negates both; `new!("P1")` is the identity; `add(i, negate(i)) == new!("P1")`; `negate(negate(i)) == i`; `add` is commutative; so M3 + m3 is P5 and m+3 + m+3 is P5
- **kind:** functional
- **record:** interval-operations
- **status:** active

### ligeti.pitch.I15 — between measures from one pitch to another
- **scope:** `Ligeti.Pitch.Interval.between/2`, every pair of pitches
- **must:** return the interval whose steps are the difference in staff position (`7 * octave + step index`) and whose semitones are `number(b) - number(a)`; `between(a, a) == new!("P1")`; `between(b, a) == negate(between(a, b))`; it never fails
- **kind:** functional
- **record:** interval-operations
- **status:** active

## Transposition

Tests: `transposition_test.exs`

### ligeti.pitch.I16 — Transposing by an interval keeps the spelling when it can
- **scope:** `Ligeti.Pitch.transpose/2`, `transpose/3` with an `Interval`, every pitch and interval whose result needs an accidental within [−2, 2]
- **must:** return the pitch on the staff position `steps` away, with the accidental that makes `number(result) == number(pitch) + semitones(interval)`; so `between(pitch, result) == interval` and `transpose(result, negate(interval)) == pitch`; C♯4 up a major third is E♯4
- **kind:** functional
- **record:** transposition-never-fails
- **status:** active

### ligeti.pitch.I17 — Transposing by an interval falls back to the default spelling
- **scope:** `Ligeti.Pitch.transpose/2`, `transpose/3` with an `Interval`, every pitch and interval whose result would need more than a double sharp or flat
- **must:** return `from_number!(number(pitch) + semitones(interval), opts)` instead of failing; so B♯3 up an augmented second is E♭4, or D♯4 with `accidentals: :sharps`
- **kind:** functional
- **record:** transposition-never-fails
- **status:** active

### ligeti.pitch.I18 — Transposing by a number uses the default spelling
- **scope:** `Ligeti.Pitch.transpose/2`, `transpose/3` with an integer or a float that is a multiple of 0.5
- **must:** return `from_number!(number(pitch) + n, opts)`, so D♭4 transposed by 0 is C♯4; any other float raises `ArgumentError`
- **kind:** functional
- **record:** transposition-never-fails
- **status:** active

## Ordering

Tests: `ordering_test.exs`

### ligeti.pitch.I19 — Pitches are totally ordered by sound, then staff position
- **scope:** `Ligeti.Pitch.compare/2`, every pair of pitches
- **must:** order by `number/1`, and pitches with the same number by staff position (`7 * octave + step index`), so `Enum.sort(pitches, Ligeti.Pitch)` sorts low to high with B♯3 before C4; return `:eq` exactly when the pitches are equal
- **kind:** functional
- **record:** pitch-total-order
- **status:** active

### ligeti.pitch.I20 — Intervals are totally ordered by semitones, then steps
- **scope:** `Ligeti.Pitch.Interval.compare/2`, every pair of intervals
- **must:** order by `semitones/1`, and intervals with the same semitones by `steps/1`, so an augmented fourth sorts before a diminished fifth; return `:eq` exactly when the intervals are equal
- **kind:** functional
- **record:** pitch-total-order
- **status:** active

## Printing

Tests: `printing_test.exs`

### ligeti.pitch.I21 — Pitches print as English note names with a scientific octave
- **scope:** `String.Chars` and `Inspect` for `Ligeti.Pitch`, every pitch
- **must:** `to_string` gives the step, the accidental suffix (`ff`, `tqf`, `f`, `qf`, none, `qs`, `s`, `tqs`, `ss`) and the octave, such as `"cs4"`, `"ctqf4"` and `"bqs-1"`; `inspect` gives `"#Ligeti.Pitch<cs4>"`
- **kind:** functional
- **record:** pitch-printed-form
- **status:** active

### ligeti.pitch.I22 — Accidentals print as their names
- **scope:** `String.Chars` and `Inspect` for `Ligeti.Pitch.Accidental`, every accidental
- **must:** `to_string` gives the name (`"sharp"`, `"three_quarters_flat"`); `inspect` gives `"#Ligeti.Pitch.Accidental<sharp>"`
- **kind:** functional
- **record:** pitch-printed-form
- **status:** active

### ligeti.pitch.I23 — Intervals print as their canonical names
- **scope:** `String.Chars` and `Inspect` for `Ligeti.Pitch.Interval`, every interval
- **must:** `to_string` gives the sign (`+` up, `-` down, none for the perfect unison), the quality letters, `+` for a quarter tone and the unsigned number, such as `"+M3"`, `"-A1"`, `"+P+4"` and `"P1"`; it never prints `~`; `new!(to_string(i)) == i`; `inspect` gives `"#Ligeti.Pitch.Interval<+M3>"`
- **kind:** functional
- **record:** pitch-printed-form
- **status:** active
