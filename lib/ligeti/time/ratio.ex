defmodule Ligeti.Time.Ratio do
  defstruct [:actual, :normal]

  alias Ligeti.Time.Multiplier

  def new(actual, normal) when is_integer(actual) and is_integer(normal) and actual > 0 and normal > 0 do
    {:ok, %__MODULE__{actual: actual, normal: normal}}
  end

  def new(a, n) when is_integer(a) and is_integer(n) do
    {:error, :not_positive}
  end

  def new!(actual, normal) do
    case new(actual, normal) do
      {:ok, ratio} -> ratio
        {:error, reason} -> raise ArgumentError, message: "cannot build Ligeti.Time.Ratio, reason: #{inspect(reason)}"
    end
  end

  def to_multiplier(%__MODULE__{actual: a, normal: n}), do: Multiplier.new!(n, a)

  defimpl String.Chars do
    def to_string(%@for{actual: a, normal: n}), do: "#{a}:#{n}"
  end

  defimpl Inspect do
    def inspect(%@for{} = ratio, _opts) do
      "#Ligeti.Time.Ratio<#{to_string(ratio)}>"
    end
  end
end
