---
modules: [Ligeti.Tree.Note, Ligeti.Tree.Chord, Ligeti.Tree.Rest, Ligeti.Tree.Skip, Ligeti.Tree.MultiMeasureRest, Ligeti.Tree.Container, Ligeti.Tree.Tuplet, Ligeti.Tree.BeforeGraceContainer, Ligeti.Tree.AfterGraceContainer, Ligeti.Tree.Score, Ligeti.Tree.StaffGroup, Ligeti.Tree.Staff, Ligeti.Tree.Voice, Ligeti.Tree.Lyrics, Ligeti.Tree.Syllable, Ligeti.Tree]
---
# ligeti.tree

## Purpose

The score tree: immutable structs for leaves (Note, Chord, Rest, Skip,
MultiMeasureRest, Syllable), containers (Container, which may be
simultaneous; Tuplet; grace containers) and contexts (Score, StaffGroup,
Staff, Voice, Lyrics). Each context has an optional name and a free
`lilypond_type`. Constructors check local validity and raise
`Ligeti.Error.Structure`, `Ligeti.Error.Duration` or `Ligeti.Error.Pitch`. `Ligeti.Tree`
computes durations and walks the tree in score order. Nodes have no parent
pointers (record `immutable-tree-paths`).

### ligeti.tree.I1 — A leaf has exactly one assignable written duration
- **scope:** `Ligeti.Tree.Note.new/2,3`, `Chord.new/2,3`, `Rest.new/1,2`, `Skip.new/1,2`, `MultiMeasureRest.new/1,2`
- **must:** accept a written duration only if `Ligeti.Duration.assignable?/1` is true, and otherwise raise `Ligeti.Error.Duration` with a message pointing to `Ligeti.Rhythm.make_leaves/2`. Never split silently
- **why:** A leaf is one notehead. Silent splitting would return several nodes where one was asked for (Q14)
- **kind:** functional
- **status:** active

### ligeti.tree.I2 — Any leaf may carry a multiplier, and only skips and multi-measure rests may carry zero
- **scope:** the `multiplier:` option on every leaf constructor, `Ligeti.Tree.duration/1`
- **must:** accept a `Ligeti.Duration.Multiplier`, or anything `Multiplier.new/1` accepts (default 1). A leaf lasts its written duration × its multiplier, so `Skip.new(1, multiplier: {5, 8})` lasts 5/8 and `Skip.new(1, multiplier: 0)` lasts 0/1. A zero multiplier on a Note, Chord or Rest raises `Ligeti.Error.Structure`
- **kind:** functional
- **record:** zero-multiplier-skips
- **status:** active

### ligeti.tree.I3 — Chords hold one or more distinct pitches, kept sorted
- **scope:** `Ligeti.Tree.Chord.new/2,3`
- **must:** raise `Ligeti.Error.Structure` for an empty pitch list. Store pitches sorted by `Ligeti.Pitch.compare/2` with exact duplicates removed. Enharmonic spellings (bs, c') are not duplicates. Per-notehead tweaks travel with their pitch
- **kind:** functional
- **record:** chord-pitch-order
- **status:** active

### ligeti.tree.I4 — Containment follows the context hierarchy
- **scope:** every container and context constructor, and `Ligeti.Tree.put_children/2`
- **must:** allow only these parent→child relations, and raise `Ligeti.Error.Structure` naming the parent, the child and the rule for anything else:
  Score→StaffGroup|Staff|Lyrics|Voice;
  StaffGroup→StaffGroup|Staff|Lyrics;
  Staff→Voice|Lyrics|Container|Tuplet|Leaf (not Syllable);
  Voice|Container|Tuplet→Container|Tuplet|Leaf (not Syllable)|Voice (when the container is simultaneous);
  Lyrics→Syllable;
  grace containers→Note|Chord|Rest|Skip.
  StaffGroup never holds a Voice directly. PianoStaff, GrandStaff and ChoirStaff are StaffGroups with that `lilypond_type`, and DrumStaff and RhythmicStaff are Staffs with that `lilypond_type`
- **kind:** functional
- **record:** containment-table
- **status:** active

### ligeti.tree.I5 — Node duration is computed, never stored
- **scope:** `Ligeti.Tree.duration/1`
- **must:** return a `Ligeti.Duration.Offset` (zero is possible, so never a Duration): written × multiplier for a leaf, 0 for grace containers and their contents, the sum of children for a sequential container or context, the maximum of children for a simultaneous one, and the content sum × ratio multiplier for a tuplet. Syllables and Lyrics have duration 0
- **kind:** functional
- **record:** node-length-is-offset
- **status:** active

### ligeti.tree.I6 — Tuplets have a positive ratio and at least one child
- **scope:** `Ligeti.Tree.Tuplet.new/2,3`
- **must:** require a `Ligeti.Duration.Ratio` (or an `{n, d}` / `"n:d"` value convertible to one) and raise `Ligeti.Error.Structure` for empty contents. Tuplets nest to any depth
- **kind:** functional
- **status:** active

### ligeti.tree.I7 — Contexts have optional names and free LilyPond types
- **scope:** `Ligeti.Tree.Score`, `StaffGroup`, `Staff`, `Voice`, `Lyrics` constructors
- **must:** accept `name:` (a non-empty string or nil) and `lilypond_type:` (a string matching `[A-Za-z]+`, defaulting to the context's own type, for example `"Staff"`) without checking that a custom type exists. A context holds `remove`, `consists`, `overrides` and `settings` lists for its `\with` block, all empty by default
- **kind:** functional
- **record:** custom-context-types
- **status:** active

### ligeti.tree.I8 — Lyrics target a voice by name
- **scope:** `Ligeti.Tree.Lyrics.new/2,3`, `Ligeti.Tree.Syllable.new/1,2`
- **must:** a Lyrics context has a required `lyricsto:` voice name. A syllable has text, an optional `:hyphen` or `:extender` after it, or is a skip (`Syllable.skip/0`). Raise `Ligeti.Error.Structure` when a syllable's text is empty or contains whitespace
- **kind:** functional
- **status:** active

### ligeti.tree.I9 — Score-level layout options
- **scope:** `Ligeti.Tree.Score.new/2,3`
- **must:** accept `polymetric: boolean` (default false), `proportional_notation: Duration | nil` (default nil) and `meter_source: String.t() | nil` (default nil; the name of the context whose time signatures govern staves without their own). They are stored on the score, and `ligeti.lilypond_file` turns them into `\layout` settings
- **kind:** functional
- **record:** polymeter-per-staff-timing
- **status:** active

### ligeti.tree.I10 — Score-order traversal is depth-first, children in order
- **scope:** `Ligeti.Tree.walk/2`, `Ligeti.Tree.leaves/1`
- **must:** visit nodes depth-first, pre-order, with children in their stored order (simultaneous children too), and grace containers before their main leaf (before-grace) or after it (after-grace). `leaves/1` returns leaves in that order
- **kind:** ordering
- **status:** active

### ligeti.tree.I11 — Equal trees are equal values
- **scope:** every node struct
- **must:** contain only plain data (no functions, pids or references), so two trees built the same way are `==` and survive `:erlang.term_to_binary/1` round trips unchanged
- **kind:** functional
- **status:** active

### ligeti.tree.I12 — Nodes inspect in a short form
- **scope:** the `Inspect` implementations of every `Ligeti.Tree.*` node
- **must:** a leaf inspects as its shorthand, such as `#Ligeti.Tree.Note<cs'4>` or `#Ligeti.Tree.Rest<r8.>`. A container or context inspects as its kind, its name if it has one, and its child count, such as `#Ligeti.Tree.Staff<"Violin" 3 children>`, and never prints its children. A full dump is still available with `IEx.Info` or `inspect(node, structs: false)`
- **why:** Error messages and IEx output must stay readable for a 400-bar score (record `error-reasons`)
- **kind:** functional
- **record:** error-reasons
- **status:** active
