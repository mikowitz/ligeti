---
modules: [Ligeti.Pitch, Ligeti.Pitch.PitchClass, Ligeti.Pitch.Interval, Ligeti.Pitch.IntervalClass, Ligeti.Pitch.Key, Ligeti.Pitch.DrumPitch, Ligeti.Pitch.Names]
---
# ligeti.pitch

## Purpose

Pitch values for notation. A `Ligeti.Pitch` is a spelled pitch: a letter, an alteration stored as integer cents, and an octave. It converts exactly to and from a pitch number, the number of semitones from middle C.

The component also provides:
- spelled pitch classes;
- intervals stored as staff steps plus cents, and interval classes, which are spelled intervals without an octave or direction;
- keys (a tonic and one of LilyPond's nine modes);
- transposition, spelled inversion and respelling;
- the english and nederlands note-name tables, which are pinned to LilyPond 2.26;
- `Ligeti.Pitch.DrumPitch`, a name from LilyPond 2.26's drum table that stands in for a pitch on percussion notes.

Every stored value is an integer. Floats appear only where a pitch number is a quarter-tone, at the public boundary (record `pitch-cents`).

### ligeti.pitch.I1 — A pitch is a letter, an alteration in cents, and an octave
- **scope:** `Ligeti.Pitch.new/3`, `Ligeti.Pitch.new/1`
- **must:** `new(letter, alteration, octave)` takes a letter `:c..:b`, an alteration in integer cents that is a multiple of 50 between −200 and 200, and any integer octave, where octave 4 contains middle C. `new/1` takes an english name (`"cs'"`), a pitch number (an integer or an x.5 float), or a Pitch. A number is spelled by the default table (I3). Any other input raises `Ligeti.Error.Pitch`
- **why:** Integer cents keep every stored value exact, and they leave room for finer microtones later without a breaking change (record `quarter-tones-only`)
- **kind:** functional
- **record:** pitch-cents
- **status:** active

### ligeti.pitch.I2 — Pitch number 0 is middle C
- **scope:** `Ligeti.Pitch.number/1`, `Ligeti.Pitch.cents/1`, `Ligeti.Pitch.from_number/1`
- **must:** `cents/1` returns the exact integer distance from c' in cents. `number/1` returns semitones: an integer when the value is whole and an x.5 float only for a quarter-tone. So `number(c')` is 0, `number(a')` is 9, `number(c)` is −12 and `number(cqs')` is 0.5. `from_number/1` accepts any integer or x.5 float (so `1.0` gives the same pitch as `1`) and raises `Ligeti.Error.Pitch` for any other value
- **kind:** functional
- **record:** middle-c-is-zero
- **status:** active

### ligeti.pitch.I3 — Numbers spell through the default table
- **scope:** `Ligeti.Pitch.from_number/1`, `Ligeti.Pitch.respell(pitch, :default)`
- **must:** spell pitch classes 0–11 as c, cs, d, ef, e, f, fs, g, af, a, bf, b, and quarter-tone classes 0.5–11.5 as cqs, dqf, dqs, eqf, eqs, fqs, gqf, gqs, aqf, aqs, bqf, bqs, in the octave that keeps the number exact
- **kind:** functional
- **record:** default-spelling-table
- **status:** active

### ligeti.pitch.I4 — Respelling never changes the sounding pitch
- **scope:** `Ligeti.Pitch.respell/2` (pitch, `:sharps | :flats | :default | %Ligeti.Pitch.Key{}`)
- **must:**
  - Every mode returns a pitch with the same `cents/1` as the input (property-tested).
  - `:sharps` uses only natural or raised alterations and `:flats` only natural or lowered ones, quarter-tones included: `respell(cqs', :flats) == dtqf'` and `respell(dqf', :sharps) == ctqs'`.
  - `:default` uses the default table.
  - A Key chooses the spelling whose letter and alteration belong to the key's scale, and otherwise falls back to the default table
- **kind:** functional
- **record:** respell-modes
- **status:** active

### ligeti.pitch.I5 — Intervals are staff steps and cents, and transposition adds them
- **scope:** `Ligeti.Pitch.Interval.new/1,2`, `between/2`, `quality/1`, `Ligeti.Pitch.transpose/2`
- **must:**
  - An interval stores two signed integers: `steps` (staff positions, so 0 is a unison and 2 is a third) and `cents`. Its quality is computed from them, never stored.
  - `new/1` parses the string form (I13), and `new/2` takes `(steps, cents)`.
  - Transposing by an interval adds its steps to the letter and octave, and its cents to the pitch: `transpose(c', "+M3") == e'` and `transpose(c', "+A2") == ds'`.
  - `between(a, b)` followed by `transpose(a, that)` gives `b`.
  - Transposing by a plain number (semitones, integer or x.5) spells the result through the default table.
  - Transposing a Pitch by an IntervalClass raises `Ligeti.Error.Pitch` with reason `:interval_class_needs_octave`, pointing to `Interval`
- **kind:** functional
- **record:** interval-steps-cents
- **status:** active

### ligeti.pitch.I6 — Spellings beyond a double accidental fold back
- **scope:** `Ligeti.Pitch.transpose/2`, `Ligeti.Pitch.invert/2`, and every function that adds an interval to a spelled pitch
- **must:** when the spelled result would need an alteration beyond ±200 cents, return instead the enharmonic spelling nearest to the target letter whose alteration is within ±200, so `cssqs'` becomes `dqs'`. The result's cents are always exact. Never raise for this
- **kind:** functional
- **record:** transpose-fold
- **status:** active

### ligeti.pitch.I7 — Pitch classes are spelled
- **scope:** `Ligeti.Pitch.PitchClass.new/1,2`, `from_pitch/1`, `number/1`, `Ligeti.Pitch.PitchClass.transpose/2`
- **must:** a pitch class is a letter and an alteration in cents, with no octave. `number/1` returns a value in [0, 12): an integer, or an x.5 float for a quarter-tone. `fs` and `gf` are different pitch classes with the same number. `transpose/2` accepts an Interval (its class is used) or an IntervalClass, and follows the same rules as I5 and I6. `between/2` returns an IntervalClass (I15)
- **kind:** functional
- **record:** spelled-pitch-class
- **status:** active

### ligeti.pitch.I8 — Inversion is spelled
- **scope:** `Ligeti.Pitch.invert/2` (pitch, axis)
- **must:** return `transpose(axis, negate(between(axis, pitch)))`. So fs' inverted around c' is gf, and e' around c' is af. The result's cents always equal `2 × cents(axis) − cents(pitch)`
- **kind:** functional
- **record:** spelled-inversion
- **status:** active

### ligeti.pitch.I9 — Equality is by spelling, and order is by sound and then by staff position
- **scope:** `==` on pitches, `Ligeti.Pitch.compare/2`, `Ligeti.Pitch.enharmonic?/2`
- **must:** `==` compares spelling, so `bs == c'` is false. `compare/2` orders by `cents/1` and then by staff position (letter index plus 7 × octave), so bs comes before c'. `enharmonic?/2` is true exactly when the cents are equal
- **kind:** functional
- **record:** pitch-equality
- **status:** active

### ligeti.pitch.I10 — Note-name tables for english and nederlands
- **scope:** `Ligeti.Pitch.Names.name/2` (pitch, language), `Ligeti.Pitch.Names.parse/2`
- **must:**
  - **english** writes the suffixes `ff tqf f qf "" qs s tqs ss` for −200 to +200 cents.
  - **nederlands** writes `eses eseh es eh "" ih is isih isis`, with the short forms for E and A: `eses eeseh es eeh` and `ases aeseh as aeh` for −200, −150, −100 and −50 cents.
  - `parse/2` also accepts LilyPond 2.26's alternative spellings: english `cx`, `c-sharp`, `c-flatflat` and the like, and nederlands `eeses`, `ees`, `aeses` and `aes`.
  - Octaves are marked relative to the octave of `c` (octave 3): one `'` per octave above it and one `,` per octave below.
  - `parse(name(p, lang), lang) == p` for every pitch in octaves 0–8
- **kind:** persisted-format
- **record:** note-name-tables
- **status:** active

### ligeti.pitch.I11 — Keys are a spelled tonic and one of LilyPond's nine modes
- **scope:** `Ligeti.Pitch.Key.new/2` (tonic, mode), `Ligeti.Pitch.Key.scale/1`
- **must:** take a tonic (a PitchClass, or anything `PitchClass.new/1` accepts) and a mode from `:major, :minor, :ionian, :dorian, :phrygian, :lydian, :mixolydian, :aeolian, :locrian`. Raise `Ligeti.Error.Pitch` for any other mode. `:minor` and `:aeolian` are distinct values with the same scale. `scale/1` returns the seven spelled pitch classes of the key
- **kind:** functional
- **record:** key-in-pitch
- **status:** active

### ligeti.pitch.I12 — Drum pitches come only from LilyPond 2.26's drum-name table
- **scope:** `Ligeti.Pitch.DrumPitch.new/1`, `names/0`, `canonical/1`
- **must:** accept exactly the 129 names in LilyPond 2.26's `drumPitchNames` (64 long and 65 short, for example `:bassdrum` and `:bd`), and raise `Ligeti.Error.Pitch` for any other atom. Keep the form given, for output. `canonical/1` returns the long name. `:tamtam` is accepted as the canonical name of `:tt`, and is written as `tt` because LilyPond defines no `tamtam` entry
- **kind:** functional
- **record:** drum-name-table
- **status:** active

### ligeti.pitch.I13 — Pitch values print readably
- **scope:** the `Inspect` and `String.Chars` implementations for Pitch, PitchClass, Interval, Key and DrumPitch
- **must:**
  - A Pitch prints its english name (`"cs'"`, `"bqf,"`), and inspects as `#Ligeti.Pitch<cs'>`.
  - A PitchClass prints as `"cs"`, and a Key as `"fs major"`.
  - An Interval prints as direction, quality, size, then an optional quarter-tone mark: `"+M3"`, `"-m6"`, `"P1"`, `"+P1+"` (raised a quarter-tone) and `"-M3~"` (lowered a quarter-tone). A unison has no direction sign. The qualities are `P`, `M`, `m`, `A`, `AA`…, `d` and `dd`…, and `Interval.new/1` parses exactly this form.
  - A DrumPitch prints the form it was given and inspects with its canonical name, so `:bd` inspects as `#Ligeti.Pitch.DrumPitch<bassdrum>`
- **kind:** functional
- **record:** pitch-printing
- **status:** active

### ligeti.pitch.I14 — Struct literals are unsupported and unchecked
- **scope:** code outside this component that builds pitch structs directly
- **must:** nothing is checked. Only the constructors guarantee these invariants. Reading and pattern-matching fields is supported, and struct literals are not
- **kind:** exception
- **target:** Ligeti.Pitch
- **record:** struct-literals-unsupported
- **status:** active

### ligeti.pitch.I15 — Interval classes are spelled, upward, and octave-free
- **scope:** `Ligeti.Pitch.IntervalClass.new/1,2`, `from_interval/1`, `invert/1`, `compare/2`, `Ligeti.Pitch.PitchClass.between/2`
- **must:**
  - An interval class stores `steps` (0–6) and `cents`, with its quality derived as for Interval. It is always measured upward: `PitchClass.between(e, c)` is m6, never −M3.
  - `from_interval/1` reduces by octaves and turns a downward interval into its upward complement: +P8 → P1, +M9 → M2, −M3 → m6. The letter relation decides the steps, so `between(c, cs)` is A1 and `between(c, cf)` is d1 (−100 cents).
  - `invert/1` returns the complement: M3 ↔ m6, A4 ↔ d5, P1 ↔ P1.
  - `compare/2` orders by steps, then by cents.
  - The string form is quality, size 1–7, then an optional quarter-tone mark, with no direction sign: `"M3"`, `"A4"`, `"M3+"`. It inspects as `#Ligeti.Pitch.IntervalClass<M3>`. `new/1` raises `Ligeti.Error.Pitch` with reason `:invalid_interval` for anything else, signed strings included
- **kind:** functional
- **record:** interval-class
- **status:** active
