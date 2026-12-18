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
