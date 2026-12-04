---
modules: [Ligeti.Pitch, Ligeti.Pitch.PitchClass, Ligeti.Pitch.Interval, Ligeti.Pitch.DrumPitch, Ligeti.Pitch.Names]
---
# ligeti.pitch

## Purpose

Pitch values for notation. A `Ligeti.Pitch` is a *spelled* pitch: diatonic
letter, alteration in quarter-tone steps, and octave. Any pitch converts to
and from a numbered pitch (semitones from middle C, in steps of 0.5). Pitch
classes, intervals, transposition, inversion and respelling all work on
these values. The component owns the english and nederlands note-name tables
that the formatter and shorthand use. It also owns `Ligeti.Pitch.DrumPitch`: an
atom from LilyPond 2.26's drum-name table, which stands in for a pitch on
percussion notes.

### ligeti.pitch.I1 — Pitches are letter, alteration and octave
- **scope:** `Ligeti.Pitch.new/3`, `Ligeti.Pitch.new/1`
- **must:** build a pitch from a letter `:c..:b`, an alteration in quarter-tone steps from −2 to +2 semitones (−2, −1.5, −1, −0.5, 0, 0.5, 1, 1.5, 2), and an integer octave where octave 4 contains middle C. Any other input raises `Ligeti.Error.Pitch`
- **why:** The struct has to be able to take arbitrary cents later without a breaking change (record `quarter-tones-only`), so the alteration is a number, not an enum
- **kind:** functional
- **status:** active

### ligeti.pitch.I2 — Numbered pitch 0 is middle C
- **scope:** `Ligeti.Pitch.number/1`, `Ligeti.Pitch.from_number/1`
- **must:** `number(c')` is 0, `number(a')` is 9 and `number(c)` is −12. Numbers are integers or halves. `from_number/1` accepts any integer or half-integer and raises `Ligeti.Error.Pitch` for anything else
- **kind:** functional
- **record:** middle-c-is-zero
- **status:** active

### ligeti.pitch.I3 — Numbers spell through the default table
- **scope:** `Ligeti.Pitch.from_number/1`, `respell_default/1`
- **must:** spell pitch classes 0–11 as c, cs, d, ef, e, f, fs, g, af, a, bf, b, and quarter-tone classes 0.5–11.5 as cqs, dqf, dqs, eqf, eqs, fqs, gqf, gqs, aqf, aqs, bqf, bqs, in the octave that keeps the number exact
- **kind:** functional
- **record:** default-spelling-table
- **status:** active

### ligeti.pitch.I4 — Respelling never changes the sounding pitch
- **scope:** `Ligeti.Pitch.respell_with_sharps/1`, `respell_with_flats/1`, `respell_default/1`, `respell_in_key/2`
- **must:** return a pitch with the same `number/1` as the input. Sharps-mode uses only natural or raised alterations, and flats-mode only natural or lowered ones. `respell_in_key/2` prefers the spelling whose letter and alteration belong to the key's scale, and otherwise falls back to the default table. Property: `number(respell_*(p)) == number(p)` for all p
- **kind:** functional
- **status:** active

### ligeti.pitch.I5 — Intervals are spelled and transposition preserves spelling arithmetic
- **scope:** `Ligeti.Pitch.Interval.new/2` (quality, size), `Ligeti.Pitch.Interval.between/2`, `Ligeti.Pitch.transpose/2`
- **must:** an interval has a diatonic size (signed, octave-compound allowed) and a semitone span, quarter-tone spans included. Transposing by a spelled interval moves the letter by its diatonic size and the number by its span, so `transpose(c', M3) == e'` and `transpose(c', A2) == ds'`. `Ligeti.Pitch.transpose/2` with a plain number transposes by semitones and then spells through the default table. `between(a, b)` followed by `transpose(a, that)` gives `b`
- **kind:** functional
- **status:** active

### ligeti.pitch.I6 — Pitch classes and inversion
- **scope:** `Ligeti.Pitch.PitchClass.from_pitch/1`, `Ligeti.Pitch.invert/2`
- **must:** a pitch class is a number in [0, 12) in steps of 0.5. `invert(p, axis)` returns the pitch whose number is `2 * number(axis) - number(p)`, spelled through the default table
- **kind:** functional
- **status:** active

### ligeti.pitch.I7 — Pitches order by number, then by letter
- **scope:** `Ligeti.Pitch.compare/2`
- **must:** order by `number/1` first, then by diatonic position (letter index plus 7 × octave), so enharmonic spellings such as bs and c' have a stable, documented order
- **kind:** functional
- **status:** active

### ligeti.pitch.I8 — Note-name tables for english and nederlands
- **scope:** `Ligeti.Pitch.Names.name/2` (pitch, language) and `Ligeti.Pitch.Names.parse/2`
- **must:** english uses suffixes `ff f tqf qf "" qs s tqs ss` for alterations −2 to +2. Nederlands uses `eses es eseh eh "" ih is isih isis`, with its irregular forms `as`, `es`, `ases`, `eses`, `aeh`, `eeh`. Octaves are marked relative to the octave of `c` (octave 3): one `'` per octave above, one `,` per octave below. `parse/2` inverts `name/2` for every pitch in octaves 0–8
- **kind:** persisted-format
- **record:** note-name-tables
- **status:** active

### ligeti.pitch.I9 — Drum pitches come only from LilyPond 2.26's drum-name table
- **scope:** `Ligeti.Pitch.DrumPitch.new/1`, `Ligeti.Pitch.DrumPitch.names/0`
- **must:** accept exactly the drum names LilyPond 2.26 defines (long and short forms, for example `:bassdrum` and `:bd`), keep the given form for output, and raise `Ligeti.Error.Pitch` for any other atom
- **kind:** functional
- **record:** drum-name-table
- **status:** active
