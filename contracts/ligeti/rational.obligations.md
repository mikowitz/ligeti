---
modules:
  - Ligeti.Rational
  - Inspect.Ligeti.Rational
  - String.Chars.Ligeti.Rational
---

# ligeti.rational

## Purpose

`Ligeti.Rational` is the exact rational arithmetic underneath every time type
in Ligeti. It is internal: composers work with `Duration`, `Offset` and
`Multiplier`, never with it directly. Every value it returns is in canonical
form (positive denominator, reduced, zero as `0/1`), so structural equality is
numeric equality and later components can compare, match and deduplicate
values without calling into this module. Negative values are allowed. It is
never called a ratio: in Ligeti a Ratio is the unreduced notation of a tuplet
(see `GLOSSARY.md`).

Contract tests live in `test/contract/ligeti/rational/`, one file per group
below. Every group includes degenerate inputs: zero, negative values,
`n == d`, `n == -d`, and integers far beyond 64 bits.

## Construction

Tests: `construction_test.exs`

### ligeti.rational.I1 — new/2 builds the value n/d
- **scope:** `Ligeti.Rational.new/2`, `Ligeti.Rational.new!/2`, every integer `n` and every nonzero integer `d`
- **must:** return `{:ok, r}` from `new/2`, and `r` from `new!/2`, where `r.num * d == n * r.den`
- **kind:** functional
- **record:** rational-new-always-tuple
- **status:** active

### ligeti.rational.I2 — A zero denominator is rejected
- **scope:** `Ligeti.Rational.new/2`, `Ligeti.Rational.new!/2`, every integer `n` with denominator `0`
- **must:** return `{:error, :zero_denominator}` from `new/2`, and raise `ArgumentError` from `new!/2` with message `"cannot build Ligeti.Rational, reason: :zero_denominator"`
- **kind:** functional
- **record:** new-bang-error-message
- **status:** active

### ligeti.rational.I3 — new/1 builds a whole number
- **scope:** `Ligeti.Rational.new/1`, `Ligeti.Rational.new!/1`, every integer `n`
- **must:** satisfy `new(n) == new(n, 1)` and `new!(n) == new!(n, 1)`
- **why:** `new` always returns a tuple and `new!` always returns the value, even where construction cannot fail, so callers never remember which `new` is infallible
- **kind:** functional
- **record:** rational-new-always-tuple
- **status:** active

### ligeti.rational.I15 — Non-integer arguments are a programmer error
- **scope:** `Ligeti.Rational.new/1`, `Ligeti.Rational.new/2`, `Ligeti.Rational.new!/1`, `Ligeti.Rational.new!/2`, with a float, a string or a `%Ligeti.Rational{}` as numerator or denominator, including with a zero denominator
- **must:** raise `FunctionClauseError`, never return an error tuple, so `new(1.5, 0)` raises instead of returning `{:error, :zero_denominator}`
- **kind:** functional
- **record:** rational-guards-for-types
- **status:** active

## Canonical form

Tests: `canonical_form_test.exs`

### ligeti.rational.I4 — Every value is canonical
- **scope:** every `%Ligeti.Rational{}` returned by any function of `Ligeti.Rational`
- **must:** have `den > 0` and `Integer.gcd(num, den) == 1`; zero is always `%{num: 0, den: 1}`
- **kind:** functional
- **record:** rational-canonical-form
- **status:** active

### ligeti.rational.I5 — Equal values are structurally equal
- **scope:** `Ligeti.Rational.new!/2`, every pair of values
- **must:** make two values `==` exactly when they are numerically equal, so `new!(2, 4) == new!(-1, -2)` and `new!(1, 2) != new!(1, 3)`
- **why:** later components compare, match and deduplicate time values with `==` and pattern matching
- **kind:** functional
- **record:** rational-canonical-form
- **status:** active

## Arithmetic

Tests: `arithmetic_test.exs`

### ligeti.rational.I6 — Addition and multiplication obey the field laws
- **scope:** `Ligeti.Rational.add/2`, `Ligeti.Rational.multiply/2`, every value
- **must:** be commutative and associative, have `new!(0)` and `new!(1)` as their identities, and satisfy `multiply(a, add(b, c)) == add(multiply(a, b), multiply(a, c))`
- **kind:** functional
- **status:** active

### ligeti.rational.I7 — Negation and reciprocal are inverses
- **scope:** `Ligeti.Rational.negate/1`, `Ligeti.Rational.reciprocal/1`, every value, every nonzero value for `reciprocal`
- **must:** satisfy `add(a, negate(a)) == new!(0)` and `multiply(a, reciprocal(a)) == new!(1)`
- **kind:** functional
- **status:** active

### ligeti.rational.I8 — Subtraction and division are defined by the inverses
- **scope:** `Ligeti.Rational.subtract/2`, `Ligeti.Rational.divide/2`, every value, every nonzero divisor
- **must:** satisfy `subtract(a, b) == add(a, negate(b))` and `divide(a, b) == multiply(a, reciprocal(b))`
- **kind:** functional
- **status:** active

### ligeti.rational.I9 — Arithmetic agrees with the integers
- **scope:** `Ligeti.Rational.add/2`, `Ligeti.Rational.subtract/2`, `Ligeti.Rational.multiply/2`, `Ligeti.Rational.divide/2`, `Ligeti.Rational.new!/2`, every integer
- **must:** satisfy `add(new!(m), new!(n)) == new!(m + n)`, and the same for `subtract` and `multiply`; and `new!(n, d) == divide(new!(n), new!(d))` for every nonzero `d`
- **why:** the field laws alone hold for structures other than the rationals; agreeing with the integers pins the operations to the real rational numbers
- **kind:** functional
- **status:** active

### ligeti.rational.I10 — Division by zero raises
- **scope:** `Ligeti.Rational.divide/2` with divisor `new!(0)`, `Ligeti.Rational.reciprocal/1` of `new!(0)`
- **must:** raise `ArithmeticError`, as `Kernel./` does
- **kind:** functional
- **record:** rational-division-by-zero-raises
- **status:** active

### ligeti.rational.I11 — Predicates
- **scope:** `Ligeti.Rational.zero?/1`, `Ligeti.Rational.integer?/1`, every value
- **must:** make `zero?(r)` true exactly when `r == new!(0)`, and `integer?(r)` true exactly when `r.den == 1`
- **kind:** functional
- **status:** active

### ligeti.rational.I16 — Operands must be rationals
- **scope:** `Ligeti.Rational.add/2`, `subtract/2`, `multiply/2`, `divide/2`, `negate/1`, `reciprocal/1`, `compare/2`, `zero?/1`, `integer?/1`, with an integer or a float as any operand
- **must:** raise `FunctionClauseError`
- **why:** strict operands keep every function's input space to one type; integers enter through `new!/1`
- **kind:** functional
- **record:** rational-guards-for-types
- **status:** active

## Ordering

Tests: `ordering_test.exs`

### ligeti.rational.I12 — compare/2 is the numeric total order
- **scope:** `Ligeti.Rational.compare/2`, every pair of values
- **must:** return `:eq` exactly when the values are `==`; return `:lt` and `:gt` in opposite argument orders; be transitive; agree with integer order on whole numbers; satisfy `compare(add(a, c), add(b, c)) == compare(a, b)`; and make `Enum.sort(list, Ligeti.Rational)` return the list in ascending order
- **kind:** functional
- **status:** active

## Printing

Tests: `printing_test.exs`

### ligeti.rational.I13 — to_string always shows the denominator
- **scope:** `String.Chars` for `Ligeti.Rational`, every value
- **must:** satisfy `to_string(r) == "#{r.num}/#{r.den}"`, so whole numbers print as `"2/1"` and `"0/1"` and the sign sits on the numerator (`"-3/8"`)
- **kind:** functional
- **record:** rational-printed-form
- **status:** active

### ligeti.rational.I14 — inspect shows the same form
- **scope:** `Inspect` for `Ligeti.Rational`, every value
- **must:** satisfy `inspect(r) == "#Ligeti.Rational<#{r.num}/#{r.den}>"`
- **kind:** functional
- **record:** rational-printed-form
- **status:** active
