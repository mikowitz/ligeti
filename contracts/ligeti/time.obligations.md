---
modules:
  - Ligeti.Time.Duration
  - Ligeti.Time.Offset
  - Ligeti.Time.Multiplier
  - Ligeti.Time.Ratio
  - Inspect.Ligeti.Time.Duration
  - Inspect.Ligeti.Time.Offset
  - Inspect.Ligeti.Time.Multiplier
  - Inspect.Ligeti.Time.Ratio
  - String.Chars.Ligeti.Time.Duration
  - String.Chars.Ligeti.Time.Offset
  - String.Chars.Ligeti.Time.Multiplier
  - String.Chars.Ligeti.Time.Ratio
---

# ligeti.time

## Purpose

The time types every other component measures with. A **Duration** is a
length, never negative. An **Offset** is a signed position relative to a
reference point the caller chooses. A **Multiplier** is a non-negative scale
factor. A **Ratio** is a tuplet's unreduced `actual:normal`, as notated. Each
is a public struct in `Ligeti.Time` with its own canonical fields (`num`/`den`,
or `actual`/`normal` for Ratio), built through `Ligeti.Rational` internally,
so structural equality is numeric equality. The component also decides which
durations are **assignable** (a single note value, possibly dotted) and splits
other durations into assignable parts. How a Duration is written in LilyPond
is the formatter's business, not this component's. Terms are defined in
`GLOSSARY.md`.

A duration is assignable when it equals `2^k * (2 - 1/2^dots)` for an integer
`k` with `-10 <= k <= 3` (a 1024th note up to a `\maxima`) and any number of
`dots >= 0`. Non-dyadic durations are never assignable.

Every `new!` raises `ArgumentError` with the message
`"cannot build <Module>, reason: <reason>"` (record `new-bang-error-message`
in `contracts/system/decisions.yml`).

Contract tests live in `test/contract/ligeti/time/`, one file per group below.
Every group includes degenerate inputs: zero, values at the 1024th and
`\maxima` limits, negative offsets, and integers far beyond 64 bits.

## Duration

Tests: `duration_test.exs`

### ligeti.time.I1 — new builds a non-negative duration
- **scope:** `Ligeti.Time.Duration.new/1`, `new/2`, `new!/1`, `new!/2`, every integer `n >= 0` and nonzero integer `d` with `n/d >= 0`
- **must:** return `{:ok, duration}` from `new` and `duration` from `new!`, where `duration.num * d == n * duration.den`, `duration.den > 0` and `Integer.gcd(duration.num, duration.den) == 1`; `new(n) == new(n, 1)` and `new!(n) == new!(n, 1)`
- **kind:** functional
- **record:** duration-canonical-fields
- **status:** active

### ligeti.time.I2 — Invalid durations are rejected
- **scope:** `Ligeti.Time.Duration.new/1`, `new/2`, `new!/1`, `new!/2`
- **must:** return `{:error, :zero_denominator}` for a zero denominator (checked before the sign) and `{:error, :negative}` for a negative value; `new!` raises `ArgumentError` with message `"cannot build Ligeti.Time.Duration, reason: :zero_denominator"` or `"cannot build Ligeti.Time.Duration, reason: :negative"`; a non-integer argument raises `FunctionClauseError`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

### ligeti.time.I3 — add is the sum of fractions
- **scope:** `Ligeti.Time.Duration.add/2`, every pair of durations
- **must:** satisfy `add(new!(a, b), new!(c, d)) == new!(a * d + c * b, b * d)`, with `new!(0)` as the identity
- **kind:** functional
- **status:** active

### ligeti.time.I4 — subtract never goes below zero
- **scope:** `Ligeti.Time.Duration.subtract/2`, every pair of durations
- **must:** satisfy `add(subtract(x, y), y) == x` when `x >= y`, and raise `ArgumentError` when `x < y`
- **why:** a duration is never negative; subtracting a longer duration is a programmer error
- **kind:** functional
- **status:** active

### ligeti.time.I5 — multiply scales by a Multiplier
- **scope:** `Ligeti.Time.Duration.multiply/2`, every duration and multiplier
- **must:** satisfy `multiply(duration, multiplier) == new!(duration.num * multiplier.num, duration.den * multiplier.den)`, with `Multiplier.new!(1)` as the identity
- **kind:** functional
- **status:** active

### ligeti.time.I6 — Durations are ordered numerically
- **scope:** `Ligeti.Time.Duration.compare/2`, `Ligeti.Time.Duration.zero?/1`, every pair of durations
- **must:** make `compare/2` return `:lt`, `:eq` or `:gt` by numeric value, so `Enum.sort(list, Ligeti.Time.Duration)` sorts ascending; make `zero?(d)` true exactly when `d == new!(0)`
- **kind:** functional
- **status:** active

### ligeti.time.I7 — dyadic? checks for a power-of-two denominator
- **scope:** `Ligeti.Time.Duration.dyadic?/1`, every duration
- **must:** return true exactly when `duration.den` is a power of two (including 1)
- **kind:** functional
- **status:** active

### ligeti.time.I8 — Operands must be the right time type
- **scope:** every function of `Ligeti.Time.Duration`, with an integer, an Offset, or a Duration where a Multiplier belongs (and the reverse)
- **must:** raise `FunctionClauseError`
- **kind:** functional
- **record:** time-types-do-not-mix
- **status:** active

## Assignability

Tests: `assignability_test.exs`

### ligeti.time.I9 — Every single note value is assignable
- **scope:** `Ligeti.Time.Duration.assignable?/1`, `Ligeti.Time.Duration.dyadic?/1`, every `2^k * (2 - 1/2^dots)` with `-10 <= k <= 3` and `dots >= 0`
- **must:** return true from `assignable?/1` for every such value, and every assignable duration is dyadic
- **kind:** functional
- **record:** assignable-limits
- **status:** active

### ligeti.time.I10 — Assignability examples
- **scope:** `Ligeti.Time.Duration.assignable?/1`
- **must:** return true for 3/2048 (dotted 1024th), 1/1024, 3/8, 2/1 (breve), 6/1 (dotted longa) and 15/1 (triple-dotted maxima); false for 1/2048 (shorter than a 1024th), 16/1 (longer than a maxima), 5/8, 0, 1/3 and 3/5 (not dyadic)
- **kind:** functional
- **record:** assignable-limits
- **status:** active

## Split

Tests: `split_test.exs`

### ligeti.time.I11 — split returns tieable assignable parts
- **scope:** `Ligeti.Time.Duration.split/2`, every positive multiple of 1/1024 and every `max_dots` from 0 to 3
- **must:** return a list of durations that sum to the input, each assignable with at most `max_dots` dots, and never longer than the part before it
- **kind:** functional
- **record:** split-longest-buildable-first
- **status:** active

### ligeti.time.I12 — split examples
- **scope:** `Ligeti.Time.Duration.split/2`
- **must:** return `[d]` for an assignable `d` within `max_dots`, `[]` for zero, and with the default `max_dots: 0`: 3/8 → [1/4, 1/8], 5/8 → [1/2, 1/8], 17/1 → [8/1, 8/1, 1/1]; with `max_dots: 2`: 15/16 → [7/8, 1/16]; with `max_dots: 1`: 3/2048 → [3/2048] and 7/2048 → [1/512, 3/2048]
- **why:** each part is the longest one that still leaves a remainder that can be built; plain longest-first would take 3/1024 from 7/2048 and strand 1/2048
- **kind:** functional
- **record:** split-longest-buildable-first
- **status:** active

### ligeti.time.I13 — split rejects durations it cannot build
- **scope:** `Ligeti.Time.Duration.split/2`
- **must:** raise `ArgumentError` for a non-dyadic duration (1/3, 3/5) and for one no list of assignable parts within `max_dots` can sum to (1/2048 for any `max_dots`; 3/2048 with `max_dots: 0`)
- **kind:** functional
- **status:** active

## Offset

Tests: `offset_test.exs`

### ligeti.time.I14 — new builds an offset of any sign from integers
- **scope:** `Ligeti.Time.Offset.new/1`, `new/2`, `new!/1`, `new!/2`, every integer `n` and nonzero integer `d`
- **must:** return `{:ok, offset}` from `new` and `offset` from `new!`, where `offset.num * d == n * offset.den`, `offset.den > 0` and `Integer.gcd(offset.num, offset.den) == 1`; return `{:error, :zero_denominator}` for a zero denominator, and `new!` raises `ArgumentError` with message `"cannot build Ligeti.Time.Offset, reason: :zero_denominator"`; an argument that is neither an integer nor a Duration raises `FunctionClauseError`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

### ligeti.time.I15 — new turns a duration into a position
- **scope:** `Ligeti.Time.Offset.new/1`, `Ligeti.Time.Offset.new!/1`, every duration
- **must:** satisfy `new(duration) == {:ok, add(new!(0), duration)}` and `new!(duration) == add(new!(0), duration)`
- **kind:** functional
- **record:** offset-from-duration
- **status:** active

### ligeti.time.I16 — add and subtract move a position by a duration
- **scope:** `Ligeti.Time.Offset.add/2`, `Ligeti.Time.Offset.subtract/2`, every offset and duration
- **must:** satisfy `add(new!(a, b), Duration.new!(c, d)) == new!(a * d + c * b, b * d)` and `subtract(add(o, d), d) == o`; results may be negative, so `subtract(new!(0), Duration.new!(1, 4)) == new!(-1, 4)`
- **kind:** functional
- **record:** time-types
- **status:** active

### ligeti.time.I17 — difference is the duration between two positions
- **scope:** `Ligeti.Time.Offset.difference/2`, every offset and duration
- **must:** satisfy `difference(add(o, d), o) == d`, and raise `ArgumentError` from `difference(a, b)` when `a` is before `b`
- **kind:** functional
- **record:** time-types
- **status:** active

### ligeti.time.I18 — Offsets are ordered numerically
- **scope:** `Ligeti.Time.Offset.compare/2`, every pair of offsets, negative ones included
- **must:** return `:lt`, `:eq` or `:gt` by numeric value, so `Enum.sort(list, Ligeti.Time.Offset)` sorts ascending
- **kind:** functional
- **status:** active

### ligeti.time.I19 — Offsets do not mix with the wrong types
- **scope:** every function of `Ligeti.Time.Offset`, and `Ligeti.Time.Duration.add/2` and `subtract/2` given an Offset
- **must:** raise `FunctionClauseError` for `add(offset, offset)`, `subtract(offset, offset)`, `difference(offset, duration)`, an integer in place of an offset or duration, and an Offset passed to `Duration.add/2` or `Duration.subtract/2`
- **kind:** functional
- **record:** time-types-do-not-mix
- **status:** active

## Multiplier

Tests: `multiplier_test.exs`

### ligeti.time.I20 — new builds a non-negative multiplier
- **scope:** `Ligeti.Time.Multiplier.new/1`, `new/2`, `new!/1`, `new!/2`
- **must:** return a canonical value equal to `n/d` for every `n/d >= 0`, zero included (`new(0) == {:ok, new!(0, 1)}`, whose `num` is 0 and `den` is 1); return `{:error, :zero_denominator}` for a zero denominator (checked first) and `{:error, :negative}` for a negative value; `new!` raises `ArgumentError` with message `"cannot build Ligeti.Time.Multiplier, reason: <reason>"`; a non-integer argument raises `FunctionClauseError`
- **why:** LilyPond scales a leaf by zero to make it take no time (`r4*0`, a zero-length rest)
- **kind:** functional
- **record:** multiplier-non-negative
- **status:** active

### ligeti.time.I21 — multiply composes multipliers
- **scope:** `Ligeti.Time.Multiplier.multiply/2`, every pair of multipliers
- **must:** satisfy `multiply(new!(a, b), new!(c, d)) == new!(a * c, b * d)`, with `new!(1)` as the identity and `new!(0)` absorbing (`multiply(m, new!(0)) == new!(0)`)
- **why:** nested tuplets multiply their multipliers
- **kind:** functional
- **status:** active

### ligeti.time.I22 — Multipliers do not mix with the wrong types
- **scope:** `Ligeti.Time.Multiplier.multiply/2`, with an integer, a Duration or an Offset as either operand
- **must:** raise `FunctionClauseError`
- **kind:** functional
- **record:** time-types-do-not-mix
- **status:** active

## Ratio

Tests: `ratio_test.exs`

### ligeti.time.I23 — A ratio keeps its notated form
- **scope:** `Ligeti.Time.Ratio.new/2`, `Ligeti.Time.Ratio.new!/2`, every pair of positive integers
- **must:** keep `actual` and `normal` exactly as given, never reduced, so `new!(6, 4) != new!(3, 2)`; return `{:error, :not_positive}` when either is zero or negative, and `new!` raises `ArgumentError` with message `"cannot build Ligeti.Time.Ratio, reason: :not_positive"`; a non-integer argument raises `FunctionClauseError`
- **kind:** functional
- **record:** ratio-actual-normal
- **status:** active

### ligeti.time.I24 — A ratio's multiplier is normal over actual
- **scope:** `Ligeti.Time.Ratio.to_multiplier/1`, every ratio
- **must:** satisfy `to_multiplier(new!(actual, normal)) == Multiplier.new!(normal, actual)`, so 3:2 gives 2/3, 6:4 gives 2/3 and 2:3 gives 3/2
- **kind:** functional
- **record:** ratio-actual-normal
- **status:** active

## Printing

Tests: `printing_test.exs`

### ligeti.time.I25 — Fractions print with their denominator
- **scope:** `String.Chars` and `Inspect` for `Ligeti.Time.Duration`, `Ligeti.Time.Offset` and `Ligeti.Time.Multiplier`, every value
- **must:** satisfy `to_string(x) == "#{x.num}/#{x.den}"` and `inspect(x) == "#<Module><#{x.num}/#{x.den}>"` (for example `#Ligeti.Time.Duration<2/1>`, `#Ligeti.Time.Offset<-1/4>`)
- **kind:** functional
- **record:** time-printed-form
- **status:** active

### ligeti.time.I26 — Ratios print as actual:normal
- **scope:** `String.Chars` and `Inspect` for `Ligeti.Time.Ratio`, every value
- **must:** satisfy `to_string(r) == "#{r.actual}:#{r.normal}"` and `inspect(r) == "#Ligeti.Time.Ratio<#{r.actual}:#{r.normal}>"`
- **kind:** functional
- **record:** time-printed-form
- **status:** active
