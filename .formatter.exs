# Used by "mix format"
[
  # StreamData is a test-only dependency, so import_deps cannot reach its
  # formatter config; these are the names it exports.
  locals_without_parens: [all: :*, check: :*, gen: :*, property: :*],
  inputs: ["{mix,.formatter}.exs", "{config,lib,test}/**/*.{ex,exs}"]
]
