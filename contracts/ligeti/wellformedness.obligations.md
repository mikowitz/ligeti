---
modules: [Ligeti.Wellformedness, Ligeti.Wellformedness.Violation]
---
# ligeti.wellformedness

## Purpose

Whole-tree checks for errors that no single constructor can see. `check/1`
returns every violation as `%Ligeti.Wellformedness.Violation{rule, path, message}`, in score
order. The formatter runs it before rendering by default (record
`check-before-render`). Some rules are opt-in. The rules marked *meter*
depend on `ligeti.meter`, so they arrive with milestone M4.

### ligeti.wellformedness.I1 — Default rules
- **scope:** `Ligeti.Wellformedness.check/1,2`
- **must:** report every instance of these default rules:
  `unclosed_spanner` (a start with no matching stop later in the same voice);
  `orphan_stop` (a stop with no open start);
  `overlapping_spanner` (a second start of the same spanner kind while one is open in the same voice; hairpins excepted, because a dynamic or a new hairpin legitimately ends one);
  `mismatched_tie` (a tie whose next leaf in the voice has different pitches, or is a rest or skip);
  `duplicate_context_name` (two contexts with the same name anywhere in the tree);
  `missing_lyrics_target` (a Lyrics `lyricsto` naming no voice in the tree);
  `instrument_outside_staff` (an instrument indicator on a leaf whose nearest enclosing staff-like context is missing, or which sits in Lyrics);
  `misplaced_time_signature` (*meter*: a time signature that isn't on the first leaf of a measure);
  `incomplete_measure` (*meter*: a voice whose total duration does not fill its last measure);
  `missing_meter` (*meter*: a staff with music but no resolvable meter, per `ligeti.meter.I3`);
  `crosses_barline` (*meter*: a leaf that starts in one measure and ends in a later one; it only arises with `rewrite_meter: false` or `check/1` called directly)
- **kind:** functional
- **record:** wellformedness-rules
- **status:** active

### ligeti.wellformedness.I2 — Opt-in rules
- **scope:** the `rules:` option of `check/2` and of the formatter's `check:` option
- **must:** run `instrument_clef` (the first clef on a staff is not one of the allowed clefs of that staff's first instrument) only when asked for by name. `check/1` never runs opt-in rules
- **kind:** functional
- **record:** no-implicit-clef
- **status:** active

### ligeti.wellformedness.I3 — Violations are complete and ordered
- **scope:** `Ligeti.Wellformedness.check/1,2`
- **must:** return all violations, not just the first, sorted by path in score order and then by rule name. A wellformed tree gives `[]`. Each violation's path addresses the offending node in the checked tree
- **kind:** ordering
- **status:** active

### ligeti.wellformedness.I4 — Rendering raises with every violation
- **scope:** `Ligeti.Error.Wellformedness`
- **must:** carry the full violation list, and have a message listing each violation as `<rule> at <path>: <message>`
- **kind:** functional
- **record:** check-before-render
- **status:** active

### ligeti.wellformedness.I5 — Every rule has a positive and a negative example
- **scope:** every rule in I1 and I2
- **must:** flag a minimal tree that breaks the rule, and leave unflagged a minimal tree that comes as close as possible without breaking it (for example, a hairpin ended by a dynamic is not `unclosed_spanner`)
- **kind:** functional
- **status:** active
