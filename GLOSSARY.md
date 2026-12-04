# ligeti

The vocabulary of ligeti, an Elixir library that builds score trees and renders them as LilyPond source.

## Pitch

**Pitch**:
A spelled pitch: a letter, an alteration and an octave, where c' (middle C) is in octave 4. Two spellings of the same sounding pitch, such as bs and c', are different pitches.
_Avoid_: note (a note is a leaf), named pitch

**Alteration**:
How far a pitch is raised or lowered from its letter, from a double flat to a double sharp in quarter-tone steps.
_Avoid_: accidental (the printed sign, not the amount)

**Pitch number**:
How far a pitch sounds above or below middle C, in semitones, where c' is 0 and a quarter-tone is a half.
_Avoid_: MIDI number, numbered pitch

**Enharmonic**:
Two pitches are enharmonic when they sound the same but are spelled differently, such as bs and c'.

**Pitch class**:
A spelled pitch without its octave, such as fs. F-sharp and g-flat are different pitch classes.
_Avoid_: note name

**Interval**:
The spelled distance between two pitches: how many staff positions apart they are, and how far apart they sound. Its quality (major, minor, perfect, augmented, diminished) follows from those two.

**Interval class**:
The spelled distance between two pitch classes, always measured upward within an octave, such as M3 or A4. In ligeti it never means the set-theory interval class (a number from 0 to 6).
_Avoid_: ic, named interval class

**Key**:
A tonic pitch class and a mode, such as fs major or d dorian.
_Avoid_: tonality, key signature (the printed indicator)

**Spelling**:
Choosing a letter and alteration for a sounding pitch. Respelling changes the letter and alteration but never the sound.
_Avoid_: enharmonic change

**Drum pitch**:
A named percussion sound from LilyPond's drum table, such as bassdrum or its short form bd. It stands in for a pitch on percussion notes.
_Avoid_: drum note, instrument

## Time

**Duration**:
A positive length of musical time: a written note value, a division to fill, or a requested length. It is never zero or negative.
_Avoid_: length, value, note value (when the signed or zero case is meant, use Offset)

**Multiplier**:
A scale factor of zero or more applied to a single leaf's length without changing how it is written, as in `R1*7/8` or `s1*0`.
_Avoid_: scale, stretch, tuplet ratio

**Offset**:
A point in musical time measured from a reference start, or the signed distance between two such points. It may be zero or negative.
_Avoid_: position, time point, start time

**Ratio**:
The proportion a tuplet prints, n:d, meaning n notes in the time of d. The composer's own numbers are kept, so 6:4 and 3:2 are different ratios.
_Avoid_: tuplet multiplier, time modification
