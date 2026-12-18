defmodule Ligeti.Generators do
  @moduledoc """
  StreamData generators shared by contract tests.

  Integers range from small values to values far beyond 64 bits. Values are
  built through their public `new!` constructors, never from struct literals,
  so a generator can never produce a value the constructor would not.
  """

  use ExUnitProperties

  alias Ligeti.Time.{Duration, Multiplier, Offset, Ratio}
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

  @doc "Any duration, zero included."
  def duration do
    gen all n <- any_integer(), d <- nonzero_integer() do
      Duration.new!(abs(n), abs(d))
    end
  end

  @doc "Any duration except zero."
  def positive_duration do
    gen all n <- nonzero_integer(), d <- nonzero_integer() do
      Duration.new!(abs(n), abs(d))
    end
  end

  @doc "Any offset, negative ones included."
  def offset do
    gen all n <- any_integer(), d <- nonzero_integer() do
      Offset.new!(n, d)
    end
  end

  @doc "Any multiplier, zero included (never negative)."
  def multiplier do
    gen all n <- any_integer(), d <- nonzero_integer() do
      Multiplier.new!(abs(n), abs(d))
    end
  end

  @doc "Any ratio: two positive integers, kept as given."
  def ratio do
    gen all actual <- positive_integer(), normal <- positive_integer() do
      Ratio.new!(actual, normal)
    end
  end

  @doc """
  The duration of a note whose base value is `2^k` whole notes, with `dots`
  augmentation dots: `2^k * (2 - 1/2^dots)`.

  `note_value(-2, 0)` is a quarter note (1/4); `note_value(-2, 1)` is a
  dotted quarter (3/8); `note_value(1, 0)` is a breve (2/1).
  """
  def note_value(k, dots) do
    base_num = Integer.pow(2, max(k, 0))
    base_den = Integer.pow(2, max(-k, 0))

    Duration.new!(
      base_num * (Integer.pow(2, dots + 1) - 1),
      base_den * Integer.pow(2, dots)
    )
  end

  @doc "Any assignable duration: a 1024th note up to a maxima, with 0 to 8 dots."
  def assignable_duration do
    gen all k <- integer(-10..3), dots <- integer(0..8) do
      note_value(k, dots)
    end
  end
end
