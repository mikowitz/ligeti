---
modules: [Ligeti.Error, Ligeti.Error.Duration, Ligeti.Error.Pitch, Ligeti.Error.Structure, Ligeti.Error.Parse, Ligeti.Error.Compiler, Ligeti.Error.Wellformedness]
---
# ligeti.error

## Purpose

Every exception ligeti raises, one module per kind of error, all under
`Ligeti.Error`. Each kind has its own fields, so callers can
`rescue Ligeti.Error.Parse` and read `line` and `column` directly. Every
message names the offending value and says what would have been valid
(record `error-modules`).

### ligeti.error.I1 — The error kinds and their fields
- **scope:** `Ligeti.Error.Duration`, `Pitch`, `Structure`, `Parse`, `Compiler`, `Wellformedness`
- **must:** each is an exception module with a `message` and these extra fields:
  `Duration`: `value`;
  `Pitch`: `value`;
  `Structure`: `node` (the offending node or term, or nil) and `rule` (an atom naming the broken rule, or nil);
  `Parse`: `line`, `column` (both 1-based) and `source`;
  `Compiler`: `reason` (`:not_found | :exit | :timeout`), `exit_status` and `log`;
  `Wellformedness`: `violations` (a list of `Ligeti.Wellformedness.Violation`)
- **kind:** functional
- **record:** error-modules
- **status:** active

### ligeti.error.I2 — Messages name the value and the fix
- **scope:** `Exception.message/1` of every `Ligeti.Error.*` module
- **must:** include an `inspect/1` of the offending value (or, for `Parse`, `line:column`), and one sentence on what was expected or which function to use instead (for example, a non-assignable duration points to `Ligeti.Rhythm.make_leaves/2`). `Wellformedness` lists each violation on its own line as `<rule> at <path>: <message>`
- **kind:** functional
- **status:** active

### ligeti.error.I3 — Ligeti raises nothing else
- **scope:** every public function of every ligeti component
- **must:** on invalid input, raise only `Ligeti.Error.*` exceptions, or `ArgumentError` for a misused `use Ligeti` and `File.Error` from `Ligeti.LilypondFile.write/2`. No `FunctionClauseError`, `MatchError` or `KeyError` escapes for input a caller can pass through the public API. Property-tested by feeding each public constructor generated invalid terms
- **kind:** functional
- **status:** active

### ligeti.error.I4 — Recognising ligeti errors
- **scope:** `Ligeti.Error.ligeti_error?/1`, `Ligeti.Error.kinds/0`
- **must:** `kinds/0` returns the six modules above, and `ligeti_error?/1` is true exactly for structs of those modules
- **kind:** functional
- **status:** active
