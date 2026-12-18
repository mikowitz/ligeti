defmodule Ligeti.Time.Duration do
  defstruct [:num, :den]

  alias Ligeti.{Rational, Time.Multiplier}

  def new(n, d \\ 1)

  def new(n, d) do
    case Rational.new(n, d) do
      {:ok, %Rational{num: n, den: d}} when n >= 0 -> {:ok, %__MODULE__{num: n, den: d}}
      {:ok, %Rational{}} -> {:error, :negative}
      {:error, _} = error -> error
    end
  end

  def new!(n, d \\ 1)

  def new!(n, d) do
    case new(n, d) do
      {:ok, dur} ->
        dur
      {:error, reason} ->
        raise ArgumentError, message: "cannot build Ligeti.Time.Duration, reason: #{inspect(reason)}"
    end
  end

  def add(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rd + rn * ld, ld * rd)
  end

  def subtract(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rd - rn * ld, ld * rd)
  end

  def multiply(%__MODULE__{num: ln, den: ld}, %Multiplier{num: rn, den: rd}) do
    new!(ln * rn, ld * rd)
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

  def dyadic?(%__MODULE__{den: d}) do
    Bitwise.band(d, d - 1) == 0
  end

  def assignable?(%__MODULE__{} = dur) do
    dyadic?(dur) && proper_length?(dur) && not_tied?(dur)
  end

  def split(%__MODULE__{num: 0}, _), do: []
  def split(%__MODULE__{} = dur, opts \\ []) do
    if !dyadic?(dur) do
      raise ArgumentError
    end

    max_dots = Keyword.get(opts, :max_dots, 0)

    if max_dots < 0 do
      raise ArgumentError
    end

    if assignable?(dur) and dots(dur) <= max_dots do
      [dur]
    else
      base = largest_assignable(dur, max_dots: max_dots)
      remainder = subtract(dur, base)
      [base | split(remainder, max_dots: max_dots)]
    end
  end

  defp largest_assignable(%__MODULE__{num: n, den: d} = dur, opts \\ []) do
    max_dots = Keyword.get(opts, :max_dots, 0)


    if assignable?(dur) and dots(dur) <= max_dots do
      dur
    else
      parts = if n < d do # less than 1 whole note
        k = Enum.find(0..100, fn j -> d <= n * 2 ** j end)

        base_d = 2 ** k

        Enum.map(0..max_dots, fn k ->
        new!(1, base_d * 2 ** k)
      end)
      else # greater than 1 whole note
        k = Enum.find(0..100, fn j ->
          d * 2 ** j < n && d * 2 ** (j + 1) >= n
        end)

        base_n = min(2 ** k, 8)

        Enum.map(0..max_dots, fn k ->
          new!(base_n, 2 ** k)
        end)
      end

      result = parts
        |> Enum.scan(&add/2)
        |> Enum.filter(fn c ->
          compare(c, dur) != :gt
          && (compare(subtract(dur, c), new!(1, 1024)) != :lt || zero?(subtract(dur, c)))
        end)
        |> List.last()

      if is_nil(result) || !assignable?(result) do
        raise ArgumentError
      end
      result
    end
  end

  defp base_duration(%__MODULE__{} = dur) do
    if dots(dur) == 0 do
      dur
    else

    end
  end

  defp dots(%__MODULE__{num: n} = dur) do
    Integer.digits(n, 2) |> Enum.sum() |> Kernel.-(1)
  end

  defp proper_length?(%__MODULE__{} = dur) do
    compare(dur, new!(1, 1024)) != :lt && compare(dur, new!(16)) == :lt
  end

  defp not_tied?(%__MODULE__{num: n}) do
    !(n |> Integer.to_string(2) |> String.match?(~r/01/))
  end

  defimpl String.Chars do
    def to_string(%@for{num: n, den: d}), do: "#{n}/#{d}"
  end

  defimpl Inspect do
    def inspect(%@for{} = dur, _opts) do
      "#Ligeti.Time.Duration<#{to_string(dur)}>"
    end
  end
end
