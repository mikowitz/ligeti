defmodule Ligeti.Rational do
  @moduledoc false

  defstruct [:num, :den]

  def new(n, d \\ 1)

  def new(n, 0) when is_integer(n), do: {:error, :zero_denominator}

  def new(n, d) when is_integer(n) and is_integer(d) do
    g = Integer.gcd(n, d)
    sign = if d < 0, do: -1, else: 1

    num = div(n, g) * sign
    den = div(d, g) * sign
    {:ok, %__MODULE__{num: num, den: den}}
  end

  def new!(n, d \\ 1)

  def new!(n, d) do
    case new(n, d) do
      {:ok, rat} ->
        rat

      {:error, reason} ->
        raise ArgumentError, message: "cannot build Ligeti.Rational, reason: #{inspect(reason)}"
    end
  end

  def add(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rd + rn * ld, ld * rd)
  end

  def subtract(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rd - rn * ld, ld * rd)
  end

  def multiply(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rn, ld * rd)
  end

  def divide(%__MODULE__{}, %__MODULE__{num: 0}), do: raise(ArithmeticError)

  def divide(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rd, ld * rn)
  end

  def negate(%__MODULE__{num: n, den: d}) do
    new!(-n, d)
  end

  def reciprocal(%__MODULE__{num: 0}), do: raise(ArithmeticError)

  def reciprocal(%__MODULE__{num: n, den: d}) do
    new!(d, n)
  end

  def compare(%__MODULE__{num: a, den: b}, %__MODULE__{num: c, den: d}) do
    cond do
      a * d == b * c -> :eq
      a * d < b * c -> :lt
      true -> :gt
    end
  end

  def zero?(%__MODULE__{num: 0, den: 1}), do: true
  def zero?(%__MODULE__{}), do: false

  def integer?(%__MODULE__{num: n, den: d}), do: rem(n, d) == 0

  defimpl String.Chars do
    def to_string(%@for{num: n, den: d}), do: "#{n}/#{d}"
  end

  defimpl Inspect do
    def inspect(%@for{} = rat, _opts) do
      "#Ligeti.Rational<#{to_string(rat)}>"
    end
  end
end
