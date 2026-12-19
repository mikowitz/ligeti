# Ligeti

Ligeti is an Elixir library for algorithmic music notation: scores built as
data, transformed by selections and edits, and engraved through LilyPond.

## Language

### Time

**Duration**:
A length of musical time, measured in whole notes; never negative.
_Avoid_: length, value, time

**Offset**:
A position in musical time, in whole notes, relative to a reference point (by
default the start of the score); may be negative, meaning before the
reference point.
_Avoid_: position, time point, start time

**Multiplier**:
A reduced, non-negative scale factor applied to a duration: a leaf's own scaling,
or the timing effect of a tuplet.
_Avoid_: ratio, factor, scale

**Ratio**:
The unreduced `actual:normal` of a tuplet as it is notated: `actual` notes in
the time of `normal` notes, so `3:2` scales durations by 2/3. Two ratios with
the same multiplier, such as `6:4` and `3:2`, are still different ratios.
_Avoid_: using "ratio" for any reduced value (that is a Multiplier), proportion

**Assignable**:
Said of a duration that can be written as a single note value, possibly with
augmentation dots: 3/8 is assignable (a dotted quarter), 5/8 is not.
_Avoid_: writable, notatable, representable

### Pitch

**Pitch**:
A spelled note: a step, an accidental and an octave. Two pitches that sound
the same but are spelled differently, such as C♯4 and D♭4, are different
pitches.
_Avoid_: note (a note is a leaf that has a pitch), tone, frequency

**Step**:
One of the seven letter names, C D E F G A B, without any accidental.
_Avoid_: letter, note name, pitch class, degree

**Accidental**:
The amount a pitch is raised or lowered from its step, in semitones: from a
double flat (−2) to a double sharp (+2), in quarter tones.
_Avoid_: alteration, inflection

**Octave**:
The scientific octave number of a pitch: middle C is C4, and the number
changes between B and C. It follows the step, not the sound: B♯3 sounds like
C4 but is in octave 3.
_Avoid_: register, octave mark (the `'` and `,` of LilyPond's way of writing it)

**Interval**:
The spelled distance from one pitch to another: a signed number of staff steps
and a signed number of semitones, read as a quality and a number (a major
third up, a minor sixth down).
_Avoid_: distance, step (a step is a letter name), transposition (that is the
operation that applies an interval)

**Transposition**:
Moving a pitch by an interval, keeping its spelling: C4 up a major third is E4,
and C♯4 up a major third is E♯4, not F4.
_Avoid_: shifting, respelling
