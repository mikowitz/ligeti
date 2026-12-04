---
modules: [Ligeti.Duration, Ligeti.Duration.Ratio]
---
# ligeti.duration

## Purpose

`Ligeti.Duration` is the exact rational number used for every written
duration, multiplier, offset and tuplet ratio in ligeti. It is always in
lowest terms with a positive denominator, so equal values are structurally
equal. It also answers the notation questions every other component asks:
whether a duration can be written as one notehead (assignable), how many dots
it needs, what LilyPond duration token it becomes, and whether it is a power
of two. Floats never appear anywhere in it.

### ligeti.duration.I1 — Durations are always in lowest terms with a positive denominator
- **scope:** `Ligeti.Duration.new/1`, `new/2`, and every function that returns a `Ligeti.Duration`
- **must:** return a struct whose numerator and denominator have gcd 1 and whose denominator is > 0, so `new(2, 4) == new(1, 2)` and `new(1, -2) == new(-1, 2)` by `==`
- **why:** Structural equality is what makes durations safe to use as map keys and in pattern matches
- **kind:** functional
- **status:** active

### ligeti.duration.I2 — A zero or non-integer denominator raises Ligeti.Error.Duration
- **scope:** `Ligeti.Duration.new/2`, `new/1`
- **must:** raise `Ligeti.Error.Duration` for a zero denominator, a float, or any non-integer component. `new/1` accepts an integer, a `{n, d}` tuple, or a `Duration`, and nothing else
- **kind:** functional
- **status:** active

### ligeti.duration.I3 — Arithmetic is exact
- **scope:** `Ligeti.Duration.add/2`, `subtract/2`, `multiply/2`, `divide/2`, `negate/1`, `abs/1`, `sum/1`
- **must:** compute the exact rational result, matching rational arithmetic for all integer inputs (property-tested against an independent fraction model). `divide/2` by zero raises `Ligeti.Error.Duration`. `sum([])` is zero. Results may be zero or negative, because offsets and differences need them
- **kind:** functional
- **status:** active

### ligeti.duration.I4 — Comparison is a total order consistent with rational value
- **scope:** `Ligeti.Duration.compare/2` and `Enum.sort/2` with the `Ligeti.Duration` module
- **must:** return `:lt`, `:eq` or `:gt` by rational value, so `Enum.sort(durations, Ligeti.Duration)` orders by value
- **kind:** functional
- **status:** active

### ligeti.duration.I5 — Assignability follows the single-notehead rule
- **scope:** `Ligeti.Duration.assignable?/1`
- **must:** return true exactly when the duration is positive, its denominator is a power of two, its numerator is 2^(k+1)−1 for a dot count k ≥ 0, its undotted base b lies between 1/1024 and 8 (`\maxima`) inclusive, and its smallest dot value b/2^k is at least 1/1024 (so `\maxima` takes up to 13 dots and a 1024th none). Every other value, including zero and negatives, returns false
- **why:** A leaf is exactly one notehead. Non-assignable durations are the rhythm layer's job (Q14)
- **kind:** functional
- **record:** assignable-range
- **status:** active

### ligeti.duration.I6 — Assignable durations render to a LilyPond duration token
- **scope:** `Ligeti.Duration.lilypond_token/1`, `dots/1`, `base/1`
- **must:** for an assignable duration, return the base token followed by one `.` per dot: `1/4 → "4"`, `3/8 → "4."`, `7/16 → "4.."`, `2 → "\\breve"`, `3 → "\\breve."`, `4 → "\\longa"`, `8 → "\\maxima"`, `1/1024 → "1024"`. Raise `Ligeti.Error.Duration` for a non-assignable duration
- **kind:** persisted-format
- **status:** active

### ligeti.duration.I7 — Tuplet ratios are kept unreduced
- **scope:** `Ligeti.Duration.Ratio` values, `Ligeti.Duration.ratio/2`, `ratio_multiplier/1`
- **must:** keep a ratio `n:d` exactly as given (6:4 stays 6:4 and is not reduced to 3:2), require positive integers, and give its multiplier as the reduced duration d/n (`ratio_multiplier(ratio(3, 2)) == new(2, 3)`)
- **why:** LilyPond prints the ratio's own numbers, so `\tuplet 6/4` and `\tuplet 3/2` look different on the page
- **kind:** functional
- **record:** tuplet-ratio-unreduced
- **status:** active

### ligeti.duration.I8 — Powers of two and the next-smaller assignable are computable
- **scope:** `Ligeti.Duration.power_of_two?/1`, `largest_assignable_at_most/1`
- **must:** `power_of_two?/1` is true for exactly 2^k for any integer k. `largest_assignable_at_most/1` returns the greatest assignable duration ≤ the argument, or nil when the argument is below 1/1024
- **why:** `make_leaves`, `split` and meter rewriting all decompose durations greedily
- **kind:** functional
- **status:** active

### ligeti.duration.I9 — Durations print readably
- **scope:** `Inspect` and `String.Chars` implementations for `Ligeti.Duration`
- **must:** `to_string(new(3, 8)) == "3/8"`, `to_string(new(2)) == "2"`, and `inspect` shows `#Ligeti.Duration<3/8>`
- **kind:** functional
- **status:** active
