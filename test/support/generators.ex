defmodule Ligeti.Generators do
  @moduledoc """
  StreamData generators shared by contract tests.

  Integers range from small values to values far beyond 64 bits. Rationals are
  built through `Ligeti.Rational.new!/2`, never from struct literals, so a
  generator can never produce a value the constructor would not.
  """

  use ExUnitProperties

  alias Ligeti.Rational

  @big Integer.pow(2, 100)

  @doc "Any integer: small ones, plus values up to ±2^100."
  def any_integer do
    one_of([integer(), integer(-@big..@big)])
  end

  @doc "Any integer except zero."
  def nonzero_integer do
    filter(any_integer(), &(&1 != 0))
  end

  @doc "Any rational, zero included."
  def rational do
    gen all n <- any_integer(), d <- nonzero_integer() do
      Rational.new!(n, d)
    end
  end

  @doc "Any rational except zero."
  def nonzero_rational do
    gen all n <- nonzero_integer(), d <- nonzero_integer() do
      Rational.new!(n, d)
    end
  end
end
