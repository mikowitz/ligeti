defmodule Ligeti.Time.Multiplier do
  defstruct [:num, :den]

  alias Ligeti.Rational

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
        raise ArgumentError, message: "cannot build Ligeti.Time.Multiplier, reason: #{inspect(reason)}"
    end
  end

  def multiply(%__MODULE__{num: ln, den: ld}, %__MODULE__{num: rn, den: rd}) do
    new!(ln * rn, ld * rd)
  end

  defimpl String.Chars do
    def to_string(%@for{num: n, den: d}), do: "#{n}/#{d}"
  end

  defimpl Inspect do
    def inspect(%@for{} = mult, _opts) do
      "#Ligeti.Time.Multiplier<#{to_string(mult)}>"
    end
  end
end
