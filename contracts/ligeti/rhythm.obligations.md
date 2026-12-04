---
modules: [Ligeti.Rhythm, Ligeti.Rhythm.Makers, Ligeti.Rhythm.Mask, Ligeti.Rhythm.Post]
---
# ligeti.rhythm

## Purpose

Bridges numbers and notation. `make_leaves/2` turns pitches and arbitrary
durations into leaves, tied notes and tuplets. Six rhythm-makers (note,
talea, even_division, tuplet, accelerando, incised) turn a list of divisions
(usually measure durations) into one container per division. Masks and
post-processing functions shape the result. Every maker's output is plain
ligeti tree data. Its central promise is that each division's container
lasts exactly as long as the division.

### ligeti.rhythm.I1 — make_leaves decomposes any positive duration
- **scope:** `Ligeti.Rhythm.make_leaves/2,3` (pitches, durations)
- **must:** for each duration, paired cyclically with the pitch list (nil gives a rest, a list gives a chord, a DrumPitch gives a drum note):
  - an assignable duration gives one leaf;
  - a non-assignable duration with a power-of-two denominator gives tied leaves in decreasing order (5/16 → 4 ~ 16) by default, or increasing with `increase_monotonic: true`;
  - any other denominator is wrapped in the smallest tuplet whose contents can then be decomposed (1/3 → `\tuplet 3/2 { 2 }`).
  Rests are never tied. The output's total duration equals the input's sum
- **kind:** functional
- **record:** make-leaves-decomposition
- **status:** active

### ligeti.rhythm.I2 — Every maker fills its divisions exactly
- **scope:** `Ligeti.Rhythm.Makers.note/2`, `talea/2`, `even_division/2`, `tuplet/2`, `accelerando/2`, `incised/2`
- **must:** return exactly one Container or Tuplet per input division, in order, each with `Ligeti.Tree.duration/1` equal in value to its division (`compare/2` returns `:eq`). Every leaf is assignable. Property-tested over random divisions and maker parameters
- **kind:** functional
- **status:** active

### ligeti.rhythm.I3 — note and talea
- **scope:** `Ligeti.Rhythm.Makers.note/2`, `talea/2`
- **must:** `note` fills each division with one logical tie. `talea` reads `counts` in units of `1/denominator`, cycling across division boundaries, where negative counts are rests. When the talea overruns a division, the count is split at the boundary and the remainder continues in the next division. `extra_counts` per division (cycled) turn a division into a tuplet with that many extra units
- **kind:** functional
- **record:** talea-semantics
- **status:** active

### ligeti.rhythm.I4 — even_division and tuplet
- **scope:** `Ligeti.Rhythm.Makers.even_division/2`, `tuplet/2`
- **must:** `even_division` fills each division with equal notes of `1/denominator`, using a tuplet when the division is not a multiple of that duration, and applies `extra_counts` as in talea. `tuplet` takes a ratio list per division (for example `[1, 2, -1]`) and makes a tuplet whose proportional contents fill the division
- **kind:** functional
- **status:** active

### ligeti.rhythm.I5 — accelerando
- **scope:** `Ligeti.Rhythm.Makers.accelerando/2` (`start`, `stop`, `written` durations)
- **must:** fill each division with notes of the `written` duration whose actual durations interpolate exponentially from `start` to `stop`, scaled so their sum equals the division exactly. The interpolation may use floats internally: each value is rounded to the nearest 1/1024 and the last note absorbs the remainder, so every stored value is an integer rational. Use per-leaf multipliers inside a 1:1 tuplet, beam the notes, and attach a `\featherDurations` literal with the ratio stop/start. A division too short for two notes falls back to `note`
- **kind:** functional
- **record:** accelerando-interpolation
- **status:** active

### ligeti.rhythm.I6 — incised
- **scope:** `Ligeti.Rhythm.Makers.incised/2`
- **must:** fill each division with `fill` notes (or rests, with `fill_with_rests: true`). Replace the start with `prefix_talea` counts and the end with `suffix_talea` counts, with `prefix_counts` and `suffix_counts` choosing how many of each per division (cycled), in units of `1/denominator`. A prefix and suffix that together exceed the division raise `Ligeti.Error.Structure`
- **kind:** functional
- **status:** active

### ligeti.rhythm.I7 — Masks and post-processing
- **scope:** `Ligeti.Rhythm.Mask.silence/2`, `sustain/2`, `Ligeti.Rhythm.Post.beam/2`, `extract_trivial/1`, `rewrite_dots/1`, `force_rest/2`, `rewrite_meter/2`
- **must:** masks select logical ties by `indices` and `period` (negative indices count from the end). `silence` turns them into rests, and `sustain` ties them to the following logical tie. `beam` adds manual beams per division over its non-rest leaves. `extract_trivial` replaces 1:1 tuplets with plain containers. `rewrite_dots` turns dotted tuplet contents into undotted ones with an adjusted ratio. `force_rest` silences the logical ties a selector chooses. `rewrite_meter` delegates to `Ligeti.Meter.rewrite/2`. Every post-processing function keeps I2's duration promise
- **kind:** functional
- **status:** active
