defmodule Ligeti.Generators do
  @moduledoc """
  StreamData generators shared by contract tests.

  Integers range from small values to values far beyond 64 bits. Values are
  built through their public `new!` constructors, never from struct literals,
  so a generator can never produce a value the constructor would not.
  """

  use ExUnitProperties

  alias Ligeti.Pitch
  alias Ligeti.Pitch.{Accidental, Interval}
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

  @doc "Any of the nine accidentals, from a double flat to a double sharp."
  def accidental do
    gen all name <-
              member_of([
                :double_flat,
                :three_quarters_flat,
                :flat,
                :quarter_flat,
                :natural,
                :quarter_sharp,
                :sharp,
                :three_quarters_sharp,
                :double_sharp
              ]) do
      Accidental.new!(name)
    end
  end

  @doc "Any pitch with an octave from -1 to 9."
  def pitch do
    gen all step <- member_of([:c, :d, :e, :f, :g, :a, :b]),
            accidental <- accidental(),
            octave <- integer(-1..9) do
      Pitch.new!(step, accidental, octave)
    end
  end

  @doc """
  Any interval without a quarter tone, up or down, from a unison to two
  octaves and a sixth, at most doubly augmented or diminished. Built with
  `Interval.new!(quality, number)`.
  """
  def twelve_tone_interval do
    gen all size <- integer(1..15),
            direction <- member_of([1, -1]),
            quality <- member_of(qualities(size)) do
      Interval.new!(quality, direction * size)
    end
  end

  @doc """
  Any interval, with or without a quarter tone, over the same range as
  `twelve_tone_interval/0`. Built from a name string such as `"-m+6"`.
  """
  def interval do
    gen all size <- integer(1..15),
            sign <- member_of(["+", "-"]),
            quality <- member_of(qualities(size)),
            mark <- member_of(["", "+", "~"]) do
      Interval.new!(sign <> quality_letters(quality) <> mark <> Integer.to_string(size))
    end
  end

  # The qualities an interval number can have, up to doubly augmented or
  # diminished. Unisons, fourths and fifths (and their octaves) are perfect;
  # a unison is never diminished.
  defp qualities(1), do: [:perfect, {:augmented, 1}, {:augmented, 2}]

  defp qualities(size) when rem(size - 1, 7) in [0, 3, 4] do
    [:perfect, {:augmented, 1}, {:augmented, 2}, {:diminished, 1}, {:diminished, 2}]
  end

  defp qualities(_size) do
    [:major, :minor, {:augmented, 1}, {:augmented, 2}, {:diminished, 1}, {:diminished, 2}]
  end

  defp quality_letters(:perfect), do: "P"
  defp quality_letters(:major), do: "M"
  defp quality_letters(:minor), do: "m"
  defp quality_letters({:augmented, n}), do: String.duplicate("A", n)
  defp quality_letters({:diminished, n}), do: String.duplicate("d", n)
end
