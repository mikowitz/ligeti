defmodule Ligeti.Time.Offset do
  defstruct [:num, :den]

  alias Ligeti.{Rational, Time.Duration}

  def new(%Duration{num: n, den: d}), do: new(n, d)

  def new(n, d \\ 1)

  def new(n, d) do
    case Rational.new(n, d) do
      {:ok, %Rational{num: n, den: d}} -> {:ok, %__MODULE__{num: n, den: d}}
      {:error, _} = error -> error
    end
  end

  def new!(%Duration{num: n, den: d}), do: new!(n, d)

  def new!(n, d \\ 1)

  def new!(n, d) do
    case new(n, d) do
      {:ok, dur} ->
        dur
      {:error, reason} ->
        raise ArgumentError, message: "cannot build Ligeti.Time.Offset, reason: #{inspect(reason)}"
    end
  end

  def add(%__MODULE__{num: ln, den: ld}, %Duration{num: rn, den: rd}) do
    new!(ln * rd + rn * ld, ld * rd)
  end

  def subtract(%__MODULE__{num: ln, den: ld}, %Duration{num: rn, den: rd}) do
    new!(ln * rd - rn * ld, ld * rd)
  end

  def difference(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    Duration.new!(ln * rd - rn * ld, ld * rd)
  end

  def compare(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}) do
    cond do
      a * d == b * c -> :eq
      a * d < b * c -> :lt
      true -> :gt
    end
  end

  defimpl String.Chars do
    def to_string(%@for{num: n, den: d}), do: "#{n}/#{d}"
  end

  defimpl Inspect do
    def inspect(%@for{} = off, _opts) do
      "#Ligeti.Time.Offset<#{to_string(off)}>"
    end
  end
end
