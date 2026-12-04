---
modules: [Ligeti.Instruments, Ligeti.Instruments.Instrument]
---
# ligeti.instruments

## Purpose

Instruments take the work out of names and transposition. Each one is a
struct with a long name, a short name (strings or markup), allowed clefs and
a default clef, a staff shape (single staff, grand staff, DrumStaff or
RhythmicStaff), and a sounding transposition. Catalogue constructors give
defaults, and every field can be overridden. An instrument is an indicator
attached to the leaf where it starts playing, so doublings are just later
attachments. It never adds a clef by itself, and it never numbers itself.

### ligeti.instruments.I1 — The v1 catalogue
- **scope:** `Ligeti.Instruments` catalogue constructors
- **must:** provide violin, viola, cello, double_bass, harp, guitar, piccolo, flute, alto_flute, oboe, english_horn, clarinet_bb, clarinet_a, bass_clarinet, bassoon, contrabassoon, soprano_sax, alto_sax, tenor_sax, baritone_sax, horn_f, trumpet_bb, trumpet_c, tenor_trombone, bass_trombone, tuba, piano, celesta, organ, percussion, marimba, vibraphone, xylophone, glockenspiel, soprano, mezzo_soprano, alto, tenor, baritone and bass. Each has the names, clefs, staff shape and transposition recorded in this component's decisions
- **kind:** functional
- **record:** instrument-catalogue
- **status:** active

### ligeti.instruments.I2 — Every field can be overridden, and nothing is auto-numbered
- **scope:** every catalogue constructor's options
- **must:** accept `name:`, `short_name:`, `clefs:`, `default_clef:`, `staff:` and `transposition:` overrides, so `violin(name: "Violin I", short_name: "Vln. I")` keeps everything else. A `default_clef` outside `clefs` raises `Ligeti.Error.Structure`. Ligeti never changes names based on how many instances a score contains
- **kind:** functional
- **record:** explicit-instrument-names
- **status:** active

### ligeti.instruments.I3 — Instruments are before-slot indicators
- **scope:** `Ligeti.Indicators.attach/3` with an instrument
- **must:** render as two before-slot lines, `\set Staff.instrumentName = <name>` and `\set Staff.shortInstrumentName = <short>`, with strings through the Scheme encoder and markup as `\markup …`. Attaching an instrument adds no clef. A second instrument later in the same staff is a doubling and renders the same way at its leaf
- **kind:** persisted-format
- **record:** no-implicit-clef
- **status:** active

### ligeti.instruments.I4 — Written and sounding pitch
- **scope:** `Ligeti.Instruments.to_written/2`, `to_sounding/2`
- **must:** an instrument's `transposition` is the interval from written to sounding pitch (B♭ clarinet: down a major second). `to_written(music, inst)` applies `Ligeti.Mutate.transpose/2` by the inverse interval, key signatures included. `to_sounding` applies the interval itself. `to_sounding(to_written(m, i), i)` restores every pitch number. Unpitched leaves are untouched. Respelling uses the default table. Clefs and octave signs are never chosen automatically
- **kind:** functional
- **record:** transposition-helper
- **status:** active

### ligeti.instruments.I5 — The horn key-signature convention is a known limit
- **scope:** `Ligeti.Instruments.to_written/2` for horn_f
- **must:** transpose key signatures like any other instrument. The traditional "no key signature, accidentals only" horn convention is deliberately not applied
- **kind:** exception
- **target:** Ligeti.Instruments.to_written/2
- **status:** active
