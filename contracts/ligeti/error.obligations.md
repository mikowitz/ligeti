---
modules: [Ligeti.Error, Ligeti.Error.Duration, Ligeti.Error.Pitch, Ligeti.Error.Structure, Ligeti.Error.Parse, Ligeti.Error.Scheme, Ligeti.Error.Compiler, Ligeti.Error.Wellformedness]
---
# ligeti.error

## Purpose

Every exception ligeti raises, one module per kind of error, all under
`Ligeti.Error`. Each kind has its own fields, so callers can
`rescue Ligeti.Error.Parse` and read `line` and `column` directly. Every
error has a `reason` atom that code can match on, and a message built from
its fields that names the offending value and says what would have been
valid (records `error-modules`, `error-reasons`).

### ligeti.error.I1 — The error kinds and their fields
- **scope:** `Ligeti.Error.Duration`, `Pitch`, `Structure`, `Parse`, `Scheme`, `Compiler`, `Wellformedness`
- **must:** each is an exception module with a `message`, a required `reason` atom, an optional `detail` string (default nil), and these extra fields:
  - `Duration`, `Pitch` and `Scheme`: `value`, the offending term.
  - `Structure`: `node` (the offending node or term, or nil) and `path` (the tree path from `Ligeti.Select.paths/2`, or nil when there is no tree).
  - `Parse`: `line`, `column` (both 1-based) and `source`.
  - `Compiler`: `exit_status` and `log`. Its reasons are `:not_found`, `:exit` and `:timeout`.
  - `Wellformedness`: `violations` (a list of `Ligeti.Wellformedness.Violation`).
- **kind:** functional
- **record:** error-modules
- **status:** active

### ligeti.error.I2 — Messages are built from the fields, name the value, and say what to do instead
- **scope:** `exception/1` and `Exception.message/1` of every `Ligeti.Error.*` module
- **must:**
  - The module builds the message from its fields. Call sites never pass message text, only `detail`, which is appended as context (for example "in Ligeti.Rhythm.Makers.talea/2").
  - Each reason has one standard sentence saying what was expected or which function to use instead. For example, `:not_assignable` points to `Ligeti.Rhythm.make_leaves/2`.
  - The message includes `inspect(value_or_node, limit: 20)`. For `Parse` it includes `line:column` instead, and for `Structure` it adds `at <path>` when a path is set.
  - `Wellformedness` lists each violation on its own line as `<rule> at <path>: <message>`.
  - No message ever prints a whole score
- **kind:** functional
- **record:** error-reasons
- **status:** active

### ligeti.error.I3 — Ligeti raises nothing else
- **scope:** every public function of every ligeti component
- **must:** on invalid input, raise only `Ligeti.Error.*` exceptions, or `ArgumentError` at compile time for a misused `use Ligeti` and `File.Error` from `Ligeti.LilypondFile.write/2` and `Ligeti.write/2`. No `FunctionClauseError`, `MatchError` or `KeyError` escapes for input a caller can pass through the public API. Property-tested by feeding each public constructor generated invalid terms
- **kind:** functional
- **status:** active

### ligeti.error.I4 — Recognising ligeti errors
- **scope:** `Ligeti.Error.ligeti_error?/1`, `Ligeti.Error.kinds/0`
- **must:** `kinds/0` returns the seven modules above, and `ligeti_error?/1` is true exactly for structs of those modules
- **kind:** functional
- **status:** active

### ligeti.error.I5 — Reasons are a closed, documented list
- **scope:** `reasons/0` of every `Ligeti.Error.*` module, and `exception/1`
- **must:** each module's `reasons/0` returns its reason atoms, and each one is documented in that module's `@moduledoc`. Building an error with a reason that isn't in the list raises `ArgumentError`, which is a bug in ligeti and never a user error. The module, its fields and its reasons are public API. Message wording is not
- **kind:** functional
- **record:** error-reasons
- **status:** active

### ligeti.error.I6 — Errors propagate unwrapped, and the first one wins
- **scope:** every public function that calls into another component, such as rendering, mutation and rhythm-makers
- **must:** let an inner `Ligeti.Error.*` propagate unchanged, never wrapped in another kind, so `rescue Ligeti.Error.Duration` catches a duration error raised during rendering. A function may set `path` or `detail` on an error it re-raises, but must not change its kind or reason. Every function except the wellformedness checks raises at the first problem it finds
- **kind:** functional
- **record:** error-propagation
- **status:** active
