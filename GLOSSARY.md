# Ligeti

Ligeti is an Elixir library for algorithmic music notation: scores built as
data, transformed by selections and edits, and engraved through LilyPond.

## Language

### Time

**Multiplier**:
A reduced, positive scale factor applied to a duration: a leaf's own scaling,
or the timing effect of a tuplet.
_Avoid_: ratio, factor, scale

**Ratio**:
The unreduced `n:d` of a tuplet as it is notated, such as `6:4` or `3:2`. Two
ratios with the same multiplier are still different ratios.
_Avoid_: using "ratio" for any reduced value (that is a Multiplier), proportion
