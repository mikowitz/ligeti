---
modules: [Ligeti.Meter]
---
# ligeti.meter

## Purpose

Meters as beat hierarchies, the measure view derived from time-signature
indicators (there is no Measure node, record `no-measure-node`), and meter
rewriting. Rewriting re-splits and re-ties leaves so the notation shows the
beat structure, as Abjad's `Meter.rewrite` does. This is the heaviest
component and the one most likely to hide subtle bugs, so its obligations are
written as properties wherever possible.

### ligeti.meter.I1 — Default beat hierarchies
- **scope:** `Ligeti.Meter.new/1` (time signature or `{n, d}`)
- **must:** build a rhythm tree whose top level is the measure.
  Numerators 1–4: n beats of 1/d.
  Compound numerators 6, 9, 12: n/3 beats of 3/d, each split into three 1/d.
  5: groups 3+2. 7: groups 3+2+2. 10: two groups of 5, each 3+2. Any other numerator: groups of 3 followed by groups of 2 (2s only if needed), greatest number of 3s first. Each group of k splits into k pulses of 1/d.
  Below the pulse, every level halves down to 1/1024
- **kind:** functional
- **record:** default-beat-groupings
- **status:** active

### ligeti.meter.I2 — Explicit hierarchies
- **scope:** `Ligeti.Meter.new/2` with `groups:` (for example `[3, 2]` for 3+2/8) or a full nested hierarchy
- **must:** use the given grouping instead of the default. Raise `Ligeti.Error.Structure` when the groups don't sum to the numerator. A non-power-of-two denominator ("irrational" meters such as 4/12) is accepted only with an explicit hierarchy
- **kind:** functional
- **status:** active

### ligeti.meter.I3 — Measures are derived from time signatures
- **scope:** `Ligeti.Meter.measures/1` (a voice, staff or score)
- **must:** return, for each voice, a list of `%{number, start_offset, meter, leaf_paths}` in order. A time signature indicator starts a new meter at its leaf, and the meter stays in force until the next one. A staff's meter resolves from its own time signatures if it has any. Otherwise it resolves from the score's `meter_source` context (a named context, typically a global voice of skips), if one is set. When the whole score has no time signature at all, the staff is in 4/4. In every other case the staff has no meter, and the `missing_meter` wellformedness rule reports it
- **kind:** functional
- **record:** meter-source
- **status:** active

### ligeti.meter.I4 — Rewriting preserves the music
- **scope:** `Ligeti.Meter.rewrite/2,3` (tree or container, meter or meters)
- **must:** leave unchanged: the sequence of logical ties' start offsets, durations and pitches; rests as rests; the root's total duration; and the placement of every indicator relative to its logical tie (start indicators on the first leaf, stop indicators on the last). Property-tested over generated rhythms and every default meter
- **kind:** functional
- **status:** active

### ligeti.meter.I5 — Rewriting follows the beat hierarchy
- **scope:** `Ligeti.Meter.rewrite/2,3`
- **must:** after rewriting, no leaf crosses a boundary of a hierarchy level higher than the level of the boundary where it starts. Each logical tie uses the fewest leaves that satisfy this, and dotted values are allowed only when the dotted leaf starts on a boundary of its own level. Abjad v3.31's `Meter.rewrite` is the reference algorithm, and the worked examples in this component's decisions are pinned
- **kind:** functional
- **record:** rewrite-meter-rule
- **status:** active

### ligeti.meter.I6 — Rewriting descends into tuplets
- **scope:** `Ligeti.Meter.rewrite/2,3` with tuplets
- **must:** rewrite each tuplet's contents against a hierarchy built from the tuplet's contents duration (its pre-multiplier duration), using the defaults of I1 for that duration as if it were a meter. Never move leaves into or out of a tuplet
- **kind:** functional
- **status:** active

### ligeti.meter.I7 — Degenerate inputs
- **scope:** `Ligeti.Meter.rewrite/2,3`, `measures/1`
- **must:** an empty container rewrites to itself. A container shorter than the meter rewrites the partial measure without padding it. Grace containers pass through unchanged. `measures/1` of an empty voice is `[]`
- **kind:** functional
- **status:** active

### ligeti.meter.I8 — Propagating time signatures into every staff
- **scope:** `Ligeti.Meter.propagate/2` (score, source context name or staff name)
- **must:** copy every time signature of the source onto the first leaf at the same offset in every other staff, splitting that staff's leaf with `Ligeti.Mutate.split/3` when no leaf starts there. Staves that already carry an identical time signature at that offset are left alone. A conflicting time signature raises `Ligeti.Error.Structure` unless the score is polymetric. Afterwards every staff resolves its meter from its own time signatures, so `\keepWithTag` part extraction keeps them
- **kind:** functional
- **record:** meter-source
- **status:** active
