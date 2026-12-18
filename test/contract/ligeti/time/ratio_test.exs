defmodule Ligeti.Time.RatioContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.{Multiplier, Ratio}

  @tag obligation: "ligeti.time.I23"
  property "a ratio keeps actual and normal exactly as given" do
    check all actual <- positive_integer(), normal <- positive_integer() do
      {:ok, ratio} = Ratio.new(actual, normal)

      assert ratio.actual == actual
      assert ratio.normal == normal
      assert Ratio.new!(actual, normal) == ratio
    end
  end

  @tag obligation: "ligeti.time.I23"
  test "ratios with the same multiplier are still different ratios" do
    assert Ratio.new!(6, 4) != Ratio.new!(3, 2)
  end

  @tag obligation: "ligeti.time.I23"
  property "zero or negative parts are not positive" do
    check all n <- positive_integer(), bad <- map(any_integer(), &(-abs(&1))) do
      assert Ratio.new(bad, n) == {:error, :not_positive}
      assert Ratio.new(n, bad) == {:error, :not_positive}

      assert_raise ArgumentError, "cannot build Ligeti.Time.Ratio, reason: :not_positive", fn ->
        Ratio.new!(bad, n)
      end
    end
  end

  @tag obligation: "ligeti.time.I23"
  property "non-integer arguments raise FunctionClauseError" do
    check all bad <- one_of([float(), string(:printable)]) do
      assert_raise FunctionClauseError, fn -> Ratio.new(bad, 2) end
      assert_raise FunctionClauseError, fn -> Ratio.new(3, bad) end
      assert_raise FunctionClauseError, fn -> Ratio.new!(bad, 2) end
      assert_raise FunctionClauseError, fn -> Ratio.new!(3, bad) end
    end
  end

  @tag obligation: "ligeti.time.I24"
  property "a ratio's multiplier is normal over actual" do
    check all actual <- positive_integer(), normal <- positive_integer() do
      assert Ratio.to_multiplier(Ratio.new!(actual, normal)) == Multiplier.new!(normal, actual)
    end
  end

  @tag obligation: "ligeti.time.I24"
  test "multiplier examples" do
    assert Ratio.to_multiplier(Ratio.new!(3, 2)) == Multiplier.new!(2, 3)
    assert Ratio.to_multiplier(Ratio.new!(6, 4)) == Multiplier.new!(2, 3)
    assert Ratio.to_multiplier(Ratio.new!(2, 3)) == Multiplier.new!(3, 2)
  end
end
