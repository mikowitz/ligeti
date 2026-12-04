---
modules: [Ligeti.Mutate]
---
# ligeti.mutate

## Purpose

Structural transforms. Each one takes a tree and explicit paths (from
`Ligeti.Select.paths/2`) and returns a new tree. When a transform is given
several paths, it applies them in reverse score order, so earlier edits
never shift later targets. Mutation keeps durations, ties and spanners
intact except where the operation exists to change them. It also provides
the whole-tree pitch transforms (`transpose/2`, `respell/2`) that move
key-signature indicators along with the pitches.

### ligeti.mutate.I1 — Multi-path transforms apply in reverse score order
- **scope:** every `Ligeti.Mutate` function that takes a list of paths
- **must:** produce the same result as applying the operation to each target separately, from the last target in score order to the first. Duplicate paths raise `Ligeti.Error.Structure`, and so do paths where one is an ancestor of another
- **kind:** ordering
- **record:** paths-for-mutate-only
- **status:** active

### ligeti.mutate.I2 — split keeps duration and pitch, and ties the pieces
- **scope:** `Ligeti.Mutate.split/3` (tree, leaf path, offsets)
- **must:** replace the leaf with leaves whose durations sum to the original and that break at the given offsets (relative to the leaf's start). Each piece is decomposed with `Ligeti.Rhythm.make_leaves/2` when it isn't assignable. Note/chord pieces carry the same pitches and are joined by ties. Rest pieces are not tied. Offsets ≤ 0 or ≥ the leaf's duration raise `Ligeti.Error.Structure`
- **kind:** functional
- **status:** active

### ligeti.mutate.I3 — split places indicators deterministically
- **scope:** `Ligeti.Mutate.split/3`
- **must:** keep before-slot, opening-slot, articulation, markup and spanner-start indicators on the first piece. Move spanner stops, the original's outgoing tie and after-slot commands to the last piece. A RepeatTie stays on the first piece
- **kind:** functional
- **record:** split-indicator-placement
- **status:** active

### ligeti.mutate.I4 — fuse turns a logical tie into the fewest leaves
- **scope:** `Ligeti.Mutate.fuse/2` (tree, path group of one logical tie)
- **must:** replace the logical tie with the fewest tied leaves of the same total duration, all inside the first leaf's parent. The first leaf's start indicators and the last leaf's stop indicators are preserved. Fusing leaves from different parents raises `Ligeti.Error.Structure`
- **kind:** functional
- **status:** active

### ligeti.mutate.I5 — wrap and replace
- **scope:** `Ligeti.Mutate.wrap/3`, `Ligeti.Mutate.replace/3`
- **must:** `wrap` puts contiguous siblings (paths sharing a parent and adjacent in order) inside a given empty Container or Tuplet, and raises `Ligeti.Error.Structure` for non-contiguous paths. Wrapping in a Container never changes total duration. `replace` swaps the node at a path for a list of nodes, which is the one transform allowed to change duration. Containment rules (`ligeti.tree.I4`) still apply to both
- **kind:** functional
- **status:** active

### ligeti.mutate.I6 — Duration preservation
- **scope:** `split/3`, `fuse/2`, `wrap/3` with a Container, `transpose/2`, `respell/2`
- **must:** leave `Ligeti.Tree.duration/1` of the root unchanged, along with the start offset of every leaf not involved (property-tested)
- **kind:** functional
- **status:** active

### ligeti.mutate.I7 — Whole-tree transposition and respelling
- **scope:** `Ligeti.Mutate.transpose/2` (tree, interval or semitones), `Ligeti.Mutate.respell/2` (tree, `:sharps | :flats | :default | %Ligeti.Pitch.Key{}`)
- **must:** transpose every pitch of every Note and Chord, any pitched-trill pitch, and every key-signature indicator (its tonic transposed by the same interval). Drum pitches, rests and skips stay unchanged. Respelling follows `Ligeti.Pitch.respell/2` and never changes a pitch's cents
- **kind:** functional
- **status:** active
