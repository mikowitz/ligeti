---
modules: [Ligeti.Compiler, Mix.Tasks.Ligeti.Docs.Images]
---
# ligeti.compiler

## Purpose

Runs a locally installed LilyPond 2.26 on ligeti output. `compile/2` takes a
`Ligeti.LilypondFile` (or `.ly` text), runs `lilypond` in a private temporary
directory, and returns the PDF, SVG or PNG output together with the warnings
parsed from LilyPond's log. The golden corpus uses those warnings to assert
a clean compile. `mix ligeti.docs.images` renders the examples marked in
`@doc` to committed SVGs. Nothing else in ligeti needs the binary.

### ligeti.compiler.I1 — Binary lookup order
- **scope:** `Ligeti.Compiler.lilypond_path/0`, `compile/2`
- **must:** use the first of: the `:lilypond_path` application env of `:ligeti`, the `LILYPOND` environment variable, `lilypond` found on `PATH`. If none resolves to an executable file, `compile/2` returns `{:error, %Ligeti.Error.Compiler{reason: :not_found}}` whose message names all three places
- **kind:** functional
- **record:** lilypond-lookup-order
- **status:** active

### ligeti.compiler.I2 — Result shape
- **scope:** `Ligeti.Compiler.compile/2`
- **must:** return `{:ok, %{output: output, warnings: warnings}}` when LilyPond exits 0, where `output` is a binary (or a list of binaries for multi-page SVG/PNG) unless `output_dir:` is given, in which case it is the list of written paths. Return `{:error, %Ligeti.Error.Compiler{reason: :exit, exit_status: n, log: text}}` on a non-zero exit. Never raise for LilyPond's own failures
- **kind:** functional
- **status:** active

### ligeti.compiler.I3 — Warnings are parsed from the log
- **scope:** `Ligeti.Compiler.parse_log/1`, `compile/2`
- **must:** return one `%{line: integer | nil, column: integer | nil, message: string}` per `warning:` entry in LilyPond's log, in log order. A log with no warnings gives `[]`. Errors that still produced output are reported as warnings with an `"error: "` message prefix
- **kind:** functional
- **status:** active

### ligeti.compiler.I4 — Formats and isolation
- **scope:** the `format:` option and the temp-directory handling of `compile/2`
- **must:** accept `:pdf` (default), `:svg` and `:png`. Run in a fresh temporary directory per call, so concurrent compiles never share files. Remove the directory afterwards, success or failure
- **kind:** non-functional
- **status:** active

### ligeti.compiler.I5 — Timeouts kill the OS process
- **scope:** the `timeout:` option (milliseconds, default 60_000)
- **must:** when LilyPond runs past the timeout, kill the OS process (not only the Elixir port) and return `{:error, %Ligeti.Error.Compiler{reason: :timeout}}`. No orphaned `lilypond` processes remain
- **kind:** non-functional
- **status:** active

### ligeti.compiler.I6 — Doc-image task renders marked examples to committed SVGs
- **scope:** `mix ligeti.docs.images`
- **must:** find every fenced `ligeti-example` block in the `@doc`/`@moduledoc` of ligeti's modules, evaluate it to a node or file, compile it to SVG, and write `doc_assets/<module>-<n>.svg`. With `--check`, compile every example without writing anything and exit non-zero if any example fails to compile or produces warnings. The task never byte-compares SVGs
- **kind:** functional
- **record:** docs-images-committed
- **status:** active

### ligeti.compiler.I7 — Integration tests are tagged
- **scope:** every test that runs the binary
- **must:** carry `@tag :lilypond`, so `mix test --exclude lilypond` passes on a machine without LilyPond
- **kind:** non-functional
- **status:** active
