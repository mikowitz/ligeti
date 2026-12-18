defmodule Ligeti.Rational.ConstructionContractTest do
  use Covenant.Case, component: "ligeti.rational", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Rational

  @big Integer.pow(2, 100)

  @tag obligation: "ligeti.rational.I1"
  property "new/2 and new!/2 build a value equal to n/d" do
    check all n <- any_integer(), d <- nonzero_integer() do
      {:ok, r} = Rational.new(n, d)

      assert r.num * d == n * r.den
      assert Rational.new!(n, d) == r
    end
  end

  @tag obligation: "ligeti.rational.I1"
  test "new/2 on degenerate inputs" do
    for {n, d, num, den} <- [
          {0, 5, 0, 1},
          {0, -5, 0, 1},
          {6, 6, 1, 1},
          {6, -6, -1, 1},
          {-6, 6, -1, 1},
          {-6, -6, 1, 1},
          {2, 4, 1, 2},
          {3, -9, -1, 3},
          {@big, div(@big, 2), 2, 1},
          {div(@big, 2), -@big, -1, 2}
        ] do
      assert {:ok, %{num: ^num, den: ^den}} = Rational.new(n, d)
    end
  end

  @tag obligation: "ligeti.rational.I2"
  property "a zero denominator is an error from new/2 and raises from new!/2" do
    check all n <- any_integer() do
      assert Rational.new(n, 0) == {:error, :zero_denominator}

      assert_raise ArgumentError, "cannot build Ligeti.Rational, reason: :zero_denominator", fn ->
        Rational.new!(n, 0)
      end
    end
  end

  @tag obligation: "ligeti.rational.I3"
  property "new/1 and new!/1 build n/1" do
    check all n <- any_integer() do
      assert Rational.new(n) == Rational.new(n, 1)
      assert Rational.new!(n) == Rational.new!(n, 1)
    end
  end

  @tag obligation: "ligeti.rational.I15"
  property "non-integer arguments raise FunctionClauseError" do
    check all bad <- one_of([float(), string(:printable), rational()]) do
      assert_raise FunctionClauseError, fn -> Rational.new(bad) end
      assert_raise FunctionClauseError, fn -> Rational.new!(bad) end
      assert_raise FunctionClauseError, fn -> Rational.new(bad, 1) end
      assert_raise FunctionClauseError, fn -> Rational.new(1, bad) end
      assert_raise FunctionClauseError, fn -> Rational.new!(bad, 1) end
      assert_raise FunctionClauseError, fn -> Rational.new!(1, bad) end
      assert_raise FunctionClauseError, fn -> Rational.new(bad, 0) end
      assert_raise FunctionClauseError, fn -> Rational.new!(bad, 0) end
    end
  end
end
