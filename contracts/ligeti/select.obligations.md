---
modules: [Ligeti.Select]
---
# ligeti.select

## Purpose

Read-and-update access to parts of a score through `Access` functions, so
selection composes with `get_in/2`, `update_in/3` and `Enum`:

```elixir
get_in(score, [Select.context("Violin_Voice"), Select.leaves()])
update_in(score, [Select.leaves(), Select.where(&Ligeti.Tree.pitched?/1)], &Ligeti.Tree.Note.transpose(&1, 2))
```

The selectors are `leaves/0`, `logical_ties/0`, `runs/0`, `tuplets/0`,
`context/1` (by name or type) and `in_range/2`. `where/1` filters single
nodes, because `Access.filter/1` works only on lists and a leaf is not a
list. `paths/2` turns selectors into explicit paths for `ligeti.mutate`
(record `paths-for-mutate-only`).

### ligeti.select.I1 — Selectors are Access functions in score order
- **scope:** `Ligeti.Select.leaves/0`, `logical_ties/0`, `runs/0`, `tuplets/0`, `context/1`, `in_range/2`, `where/1`
- **must:** each returns a 3-arity function usable as an `Access` key. `get_in` returns matches in score order (`ligeti.tree.I10`) and composes by nesting: `[context("A"), leaves()]` gives the leaves of context A only. A selector that matches nothing returns `[]`
- **kind:** ordering
- **status:** active

### ligeti.select.I2 — Logical ties and runs
- **scope:** `Ligeti.Select.logical_ties/0`, `runs/0`
- **must:** a logical tie is a maximal sequence of leaves joined by Tie indicators (tie on the earlier leaf) or RepeatTie indicators (on the later leaf) within one voice, so an untied leaf is a logical tie of one. A run is a maximal sequence of consecutive Note/Chord leaves in one voice with no Rest, MultiMeasureRest or Skip between them. Both may cross container and tuplet boundaries. Grace leaves are never part of either
- **kind:** functional
- **status:** active

### ligeti.select.I3 — Range selection by offset
- **scope:** `Ligeti.Select.in_range/2`
- **must:** select the leaves whose start offset (from the start of the node being accessed, multipliers and tuplet ratios included) lies in `[start, stop)`. Zero-duration grace leaves are selected exactly when their main leaf is
- **kind:** functional
- **record:** grace-offsets
- **status:** active

### ligeti.select.I4 — update_in replaces like with like
- **scope:** `update_in/3` and `get_and_update_in/3` through ligeti selectors
- **must:** for single-node selectors, the callback's return value replaces the node. If the result is not a node of the same struct module with the same `Ligeti.Tree.duration/1`, raise `Ligeti.Error.Structure` that points to `ligeti.mutate`. For grouped selectors (`logical_ties`, `runs`), the callback receives the group as a list and must return a list of the same length whose items each meet the single-node rule. Every node not selected comes out `==` to before
- **kind:** functional
- **record:** update-in-same-shape
- **status:** active

### ligeti.select.I5 — pop_in raises
- **scope:** `pop_in/2` through any ligeti selector
- **must:** raise `Ligeti.Error.Structure` explaining that removal is structural and belongs to `Ligeti.Mutate`
- **kind:** functional
- **status:** active

### ligeti.select.I6 — Paths for mutation
- **scope:** `Ligeti.Select.paths/2`
- **must:** return the explicit child-index path of every node (or every group of nodes) the selector list matches, in score order. Each path is valid only for the tree it was taken from: `Ligeti.Tree.fetch!(tree, path)` returns the matched node
- **kind:** functional
- **record:** paths-for-mutate-only
- **status:** active
