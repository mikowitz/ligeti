defmodule Ligeti.RationalTest do
  use ExUnit.Case, async: true

  # Record rational-separate-internal: Ligeti.Rational is internal and
  # undocumented. Not a contract test: hidden docs are an Elixir detail.
  test "Ligeti.Rational has no module documentation" do
    assert {:docs_v1, _, :elixir, _, :hidden, _, _} = Code.fetch_docs(Ligeti.Rational)
  end
end
