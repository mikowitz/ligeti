defmodule Ligeti.Time.MultiplierContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.{Duration, Multiplier}

  @tag obligation: "ligeti.time.I20"
  property "new/2 and new!/2 build a canonical non-negative multiplier equal to n/d" do
    check all n <- map(any_integer(), &abs/1), d <- map(nonzero_integer(), &abs/1) do
      {:ok, m} = Multiplier.new(n, d)

      assert m.num * d == n * m.den
      assert m.den > 0
      assert Integer.gcd(m.num, m.den) == 1
      assert Multiplier.new!(n, d) == m
      assert Multiplier.new(-n, -d) == {:ok, m}
    end
  end

  @tag obligation: "ligeti.time.I20"
  property "new/1 and new!/1 build n/1" do
    check all n <- map(any_integer(), &abs/1) do
      assert Multiplier.new(n) == Multiplier.new(n, 1)
      assert Multiplier.new!(n) == Multiplier.new!(n, 1)
    end
  end

  @tag obligation: "ligeti.time.I20"
  property "a zero denominator is an error, checked before the sign" do
    check all n <- any_integer() do
      assert Multiplier.new(n, 0) == {:error, :zero_denominator}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Time.Multiplier, reason: :zero_denominator",
                   fn -> Multiplier.new!(n, 0) end
    end
  end

  @tag obligation: "ligeti.time.I20"
  property "zero is a multiplier, whatever the denominator" do
    # LilyPond's zero-length rest r4*0 scales a quarter rest by 0.
    check all d <- nonzero_integer() do
      assert {:ok, %{num: 0, den: 1}} = Multiplier.new(0, d)
      assert Multiplier.new(0) == Multiplier.new(0, d)
    end
  end

  @tag obligation: "ligeti.time.I20"
  property "a negative value is an error" do
    check all n <- map(nonzero_integer(), &abs/1), d <- map(nonzero_integer(), &abs/1) do
      assert Multiplier.new(-n, d) == {:error, :negative}
      assert Multiplier.new(n, -d) == {:error, :negative}
      assert Multiplier.new(-n) == {:error, :negative}

      assert_raise ArgumentError, "cannot build Ligeti.Time.Multiplier, reason: :negative", fn ->
        Multiplier.new!(-n, d)
      end
    end
  end

  @tag obligation: "ligeti.time.I20"
  property "non-integer arguments raise FunctionClauseError" do
    check all bad <- one_of([float(), string(:printable)]) do
      assert_raise FunctionClauseError, fn -> Multiplier.new(bad) end
      assert_raise FunctionClauseError, fn -> Multiplier.new!(bad) end
      assert_raise FunctionClauseError, fn -> Multiplier.new(bad, 1) end
      assert_raise FunctionClauseError, fn -> Multiplier.new(1, bad) end
      assert_raise FunctionClauseError, fn -> Multiplier.new(bad, 0) end
    end
  end

  @tag obligation: "ligeti.time.I21"
  property "multiply is the product of fractions" do
    check all a <- map(any_integer(), &abs/1),
              b <- map(nonzero_integer(), &abs/1),
              c <- map(any_integer(), &abs/1),
              d <- map(nonzero_integer(), &abs/1) do
      assert Multiplier.multiply(Multiplier.new!(a, b), Multiplier.new!(c, d)) ==
               Multiplier.new!(a * c, b * d)
    end
  end

  @tag obligation: "ligeti.time.I21"
  property "1 is the identity of multiply" do
    check all m <- multiplier() do
      assert Multiplier.multiply(m, Multiplier.new!(1)) == m
    end
  end

  @tag obligation: "ligeti.time.I21"
  property "multiplying by 0 gives 0" do
    check all m <- multiplier() do
      assert Multiplier.multiply(m, Multiplier.new!(0)) == Multiplier.new!(0)
    end
  end

  @tag obligation: "ligeti.time.I22"
  property "operands of the wrong type raise FunctionClauseError" do
    check all m <- multiplier(), d <- duration(), o <- offset(), i <- any_integer() do
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(m, i) end
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(i, m) end
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(m, d) end
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(d, m) end
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(m, o) end
      assert_raise FunctionClauseError, fn -> Multiplier.multiply(o, m) end
    end
  end

  @tag obligation: "ligeti.time.I22"
  test "a multiplier is not a duration" do
    refute Multiplier.new!(1, 2) == Duration.new!(1, 2)
  end
end
