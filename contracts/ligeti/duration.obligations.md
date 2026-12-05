---
modules: [Ligeti.Duration, Ligeti.Duration.Offset, Ligeti.Duration.Multiplier, Ligeti.Duration.Ratio, Ligeti.Duration.Rational]
---
# ligeti.duration

## Purpose

The four exact, integer-only values that every other component uses for musical time:

- **`Ligeti.Duration`** is a positive length: a written note value, a division to fill, or a requested length.
- **`Ligeti.Duration.Offset`** is a point on the timeline or a signed distance between two points. It may be zero or negative, and it is also how long a node lasts.
- **`Ligeti.Duration.Multiplier`** scales a single leaf. It is zero or more.
- **`Ligeti.Duration.Ratio`** is the n:d a tuplet prints. It keeps the composer's numbers.

The first three are kept in lowest terms, so values that are equal compare equal with `==`. The shared rational arithmetic lives in the internal `Ligeti.Duration.Rational`, and each public type enforces its own rules in its constructor. Duration also answers the notation questions: whether a length is one notehead (assignable), how many dots it needs, and which LilyPond token it becomes. Floats never appear in this component (record `four-time-types`).

### ligeti.duration.I1 — Each type keeps its own value rules
- **scope:** every function in this component that returns a `Duration`, `Offset`, `Multiplier` or `Ratio`
- **must:** return a struct with integer `numerator` and `denominator` fields that obeys its type's rules:

  | Type | Sign | Lowest terms |
  |---|---|---|
  | Duration | > 0 | yes |
  | Offset | any | yes |
  | Multiplier | ≥ 0 | yes |
  | Ratio | both parts > 0 | no |

  The denominator is always > 0. So `Duration.new(2, 4) == Duration.new(1, 2)`, `Offset.new(1, -2) == Offset.new(-1, 2)`, and `Ratio.new(6, 4) != Ratio.new(3, 2)`
- **why:** Structural equality makes the reduced types safe as map keys and in pattern matches. A Ratio's numbers are what LilyPond prints
- **kind:** functional
- **record:** four-time-types
- **status:** active

### ligeti.duration.I2 — Constructors accept integers, pairs and the other time types, and nothing else
- **scope:** `new/1` and `new/2` of `Duration`, `Offset`, `Multiplier` and `Ratio`
- **must:** `new/2` takes two integers. `new/1` takes an integer, an `{n, d}` tuple of integers, or a value of the same type. The Duration, Offset and Multiplier constructors also convert from each other by rational value: `Offset.new(duration)` always succeeds, `Duration.new(offset)` succeeds only for a positive offset, and `Multiplier.new(offset)` only for a non-negative one. `Ratio.new/1` takes only `{n, d}` or a Ratio. Raise `Ligeti.Error.Duration`, with the input exactly as given as its `value` (so `Duration.new(1, 0)` reports `{1, 0}`), and reason:
  - `:zero_denominator` for a zero denominator (`Ratio.new(3, 0)`);
  - `:invalid_input` for a float, any non-integer part, or any other term (a string, `nil`, a list, a map, a tuple that isn't a pair, or for `Ratio.new/1` another time type);
  - `:not_positive` for a Duration or Ratio part that is zero or negative (`Duration.new(0)`);
  - `:negative` for a Multiplier below zero
- **kind:** functional
- **record:** duration-strictly-positive
- **status:** active

### ligeti.duration.I3 — Arithmetic within a type is exact and stays inside the type
- **scope:** `Duration.add/2`, `subtract/2`, `sum/1`. `Offset.add/2`, `subtract/2`, `negate/1`, `abs/1`, `sum/1`. `Multiplier.multiply/2`
- **must:** compute the exact rational result (property-tested against an independent fraction model) and return the same type. There is no Duration × Duration: `Duration.multiply/2` takes only a Multiplier or a Ratio (I4). A Duration operation whose result is zero or negative raises `Ligeti.Error.Duration` with reason `:not_positive`, and so does `Duration.sum([])`, so a calculation that can reach zero or go negative must be done in Offsets. `Offset.sum([])` is `0/1`
- **kind:** functional
- **record:** duration-strictly-positive
- **status:** active

### ligeti.duration.I4 — Mixed arithmetic follows one fixed table
- **scope:** the mixed-type clauses of `add/2`, `subtract/2`, `multiply/2` and `divide/2` in `Duration` and `Offset`, and `Multiplier.multiply/2`
- **must:** support exactly these combinations, and raise `Ligeti.Error.Duration` with reason `:unsupported_operation` for any other, Duration × Duration and Offset × Offset included:

  | Left | Op | Right | Result |
  |---|---|---|---|
  | Offset | + / − | Duration or Offset | Offset |
  | Duration | × | Multiplier | Duration (a zero multiplier raises `:not_positive`) |
  | Offset | × | Multiplier | Offset |
  | Duration or Offset | × | Ratio | the left type, scaled by d/n |
  | Multiplier | × | Multiplier | Multiplier |
  | Duration | ÷ | Duration | Multiplier (`3/4 ÷ 1/8 == 6`) |
  | Duration | ÷ | positive integer | Duration (a negative integer raises `:not_positive`) |
  | Offset | ÷ | non-zero integer | Offset |
  | Offset | ÷ | non-zero Offset | `{n, d}` integer tuple in lowest terms, denominator > 0 |

  Dividing by zero (the integer 0 or a zero Offset) raises with reason `:division_by_zero`
- **kind:** functional
- **record:** mixed-time-arithmetic
- **status:** active

### ligeti.duration.I5 — Assignability follows the single-notehead rule
- **scope:** `Ligeti.Duration.assignable?/1`
- **must:** return true exactly when the denominator is a power of two and the numerator is 2^(k+1)−1 for a dot count k ≥ 0, the undotted base b lies between 1/1024 and 8 (`\maxima`) inclusive, and the smallest dot value b/2^k is at least 1/1024. So `\maxima` takes up to 13 dots and a 1024th none. It accepts only Durations, which are always positive
- **why:** A leaf is exactly one notehead. Non-assignable durations are the rhythm layer's job (Q14)
- **kind:** functional
- **record:** assignable-range
- **status:** active

### ligeti.duration.I6 — Assignable durations render to a LilyPond duration token
- **scope:** `Ligeti.Duration.lilypond_token/1`, `dots/1`, `base/1`
- **must:** for an assignable duration, return the base token followed by one `.` per dot: `1/4 → "4"`, `3/8 → "4."`, `7/16 → "4.."`, `2 → "\\breve"`, `3 → "\\breve."`, `4 → "\\longa"`, `8 → "\\maxima"`, `1/1024 → "1024"`. Raise `Ligeti.Error.Duration` with reason `:not_assignable` for a non-assignable duration
- **kind:** persisted-format
- **status:** active

### ligeti.duration.I7 — Ratios are kept unreduced, and fit/2 picks printed numbers by one rule
- **scope:** `Ligeti.Duration.Ratio.new/1,2`, `multiplier/1`, `fit/2`
- **must:** keep a ratio n:d exactly as given (6:4 stays 6:4). `multiplier/1` returns the reduced Multiplier d/n (`multiplier(new(6, 4)) == Multiplier.new(2, 3)`). `fit(contents, target)` takes the written Durations of the tuplet's contents (a list) and the target Duration. It uses as its unit the largest duration that divides every content duration and the target, and returns (sum of contents ÷ unit):(target ÷ unit) unreduced. In a 1/4 target: six 1/16s give 6:4, three 1/8s give 3:2, and 1/4 + 1/16 gives 5:4. An empty contents list raises `Ligeti.Error.Duration` with reason `:invalid_input`. Ratio has no `compare/2`, and its equality is structural
- **why:** LilyPond prints the ratio's own numbers, so `\tuplet 6/4` and `\tuplet 3/2` look different on the page
- **kind:** functional
- **record:** tuplet-ratio-unreduced
- **status:** active

### ligeti.duration.I8 — Powers of two and the next-smaller assignable are computable
- **scope:** `Ligeti.Duration.power_of_two?/1`, `Ligeti.Duration.Multiplier.power_of_two?/1`, `Ligeti.Duration.largest_assignable_at_most/1`
- **must:** `power_of_two?/1` is true exactly for 2^k with integer k (and false for a zero multiplier). `largest_assignable_at_most/1` takes a Duration or an Offset and returns the greatest assignable Duration ≤ it, or nil when it is below 1/1024
- **why:** `make_leaves`, `split` and meter rewriting all decompose durations greedily
- **kind:** functional
- **status:** active

### ligeti.duration.I9 — Time values print readably
- **scope:** the `Inspect` and `String.Chars` implementations of all four types
- **must:**
  - Duration and Offset always print as `n/d`: `"3/8"`, `"4/1"`, `"0/1"`, `"-3/8"`.
  - Multiplier prints in its shortest form: `"0"`, `"2"`, `"3/2"`.
  - Ratio prints as `"6:4"`.
  - `inspect` wraps the printed form in the module name, as in `#Ligeti.Duration<4/1>`, `#Ligeti.Duration.Offset<-3/8>`, `#Ligeti.Duration.Multiplier<2>` and `#Ligeti.Duration.Ratio<6:4>`
- **kind:** functional
- **record:** time-value-printing
- **status:** active

### ligeti.duration.I10 — Comparison is a total order by rational value across the three time types
- **scope:** `compare/2` of `Duration`, `Offset` and `Multiplier`, and `Enum.sort/2` with any of those modules
- **must:** accept any mix of Duration, Offset and Multiplier and return `:lt`, `:eq` or `:gt` by rational value, so `Enum.sort(values, Ligeti.Duration.Offset)` orders a mixed list by value. A Ratio argument raises `Ligeti.Error.Duration` with reason `:unsupported_operation`
- **kind:** functional
- **record:** cross-type-compare
- **status:** active

### ligeti.duration.I11 — Struct literals are unsupported and unchecked
- **scope:** code outside this component that builds `%Ligeti.Duration{}` and the other three structs directly
- **must:** nothing is checked. Only `new/1` and `new/2` guarantee I1. Reading and pattern-matching the `numerator` and `denominator` fields is supported, and the docs say struct literals are not
- **kind:** exception
- **target:** Ligeti.Duration
- **record:** struct-literals-unsupported
- **status:** active
