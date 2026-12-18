defmodule Ligeti.Rational.ArithmeticContractTest do
  use Covenant.Case, component: "ligeti.rational", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Rational

  @tag obligation: "ligeti.rational.I6"
  property "add and multiply are commutative" do
    check all a <- rational(), b <- rational() do
      assert Rational.add(a, b) == Rational.add(b, a)
      assert Rational.multiply(a, b) == Rational.multiply(b, a)
    end
  end

  @tag obligation: "ligeti.rational.I6"
  property "add and multiply are associative" do
    check all a <- rational(), b <- rational(), c <- rational() do
      assert Rational.add(Rational.add(a, b), c) == Rational.add(a, Rational.add(b, c))

      assert Rational.multiply(Rational.multiply(a, b), c) ==
               Rational.multiply(a, Rational.multiply(b, c))
    end
  end

  @tag obligation: "ligeti.rational.I6"
  property "0 is the identity of add and 1 is the identity of multiply" do
    check all a <- rational() do
      assert Rational.add(a, Rational.new!(0)) == a
      assert Rational.multiply(a, Rational.new!(1)) == a
    end
  end

  @tag obligation: "ligeti.rational.I6"
  property "multiply distributes over add" do
    check all a <- rational(), b <- rational(), c <- rational() do
      assert Rational.multiply(a, Rational.add(b, c)) ==
               Rational.add(Rational.multiply(a, b), Rational.multiply(a, c))
    end
  end

  @tag obligation: "ligeti.rational.I7"
  property "a value plus its negation is 0" do
    check all a <- rational() do
      assert Rational.add(a, Rational.negate(a)) == Rational.new!(0)
    end
  end

  @tag obligation: "ligeti.rational.I7"
  property "a nonzero value times its reciprocal is 1" do
    check all a <- nonzero_rational() do
      assert Rational.multiply(a, Rational.reciprocal(a)) == Rational.new!(1)
    end
  end

  @tag obligation: "ligeti.rational.I8"
  property "subtract adds the negation" do
    check all a <- rational(), b <- rational() do
      assert Rational.subtract(a, b) == Rational.add(a, Rational.negate(b))
    end
  end

  @tag obligation: "ligeti.rational.I8"
  property "divide multiplies by the reciprocal" do
    check all a <- rational(), b <- nonzero_rational() do
      assert Rational.divide(a, b) == Rational.multiply(a, Rational.reciprocal(b))
    end
  end

  @tag obligation: "ligeti.rational.I9"
  property "add, subtract and multiply agree with integer arithmetic" do
    check all m <- any_integer(), n <- any_integer() do
      assert Rational.add(Rational.new!(m), Rational.new!(n)) == Rational.new!(m + n)
      assert Rational.subtract(Rational.new!(m), Rational.new!(n)) == Rational.new!(m - n)
      assert Rational.multiply(Rational.new!(m), Rational.new!(n)) == Rational.new!(m * n)
    end
  end

  @tag obligation: "ligeti.rational.I9"
  property "n/d is n divided by d" do
    check all n <- any_integer(), d <- nonzero_integer() do
      assert Rational.new!(n, d) == Rational.divide(Rational.new!(n), Rational.new!(d))
    end
  end

  @tag obligation: "ligeti.rational.I10"
  property "dividing by zero and the reciprocal of zero raise ArithmeticError" do
    check all a <- rational() do
      assert_raise ArithmeticError, fn -> Rational.divide(a, Rational.new!(0)) end
    end

    assert_raise ArithmeticError, fn -> Rational.reciprocal(Rational.new!(0)) end
  end

  @tag obligation: "ligeti.rational.I11"
  property "zero? is true exactly for 0, integer? exactly for a denominator of 1" do
    check all a <- rational() do
      assert Rational.zero?(a) == (a == Rational.new!(0))
      assert Rational.integer?(a) == (a.den == 1)
    end
  end

  @tag obligation: "ligeti.rational.I11"
  test "predicate examples" do
    assert Rational.zero?(Rational.new!(0, 5))
    refute Rational.zero?(Rational.new!(1, 5))
    assert Rational.integer?(Rational.new!(4, 2))
    refute Rational.integer?(Rational.new!(1, 2))
  end

  @tag obligation: "ligeti.rational.I16"
  property "a non-rational operand raises FunctionClauseError" do
    check all r <- rational(), bad <- one_of([any_integer(), float()]) do
      assert_raise FunctionClauseError, fn -> Rational.add(r, bad) end
      assert_raise FunctionClauseError, fn -> Rational.add(bad, r) end
      assert_raise FunctionClauseError, fn -> Rational.subtract(r, bad) end
      assert_raise FunctionClauseError, fn -> Rational.subtract(bad, r) end
      assert_raise FunctionClauseError, fn -> Rational.multiply(r, bad) end
      assert_raise FunctionClauseError, fn -> Rational.multiply(bad, r) end
      assert_raise FunctionClauseError, fn -> Rational.divide(r, bad) end
      assert_raise FunctionClauseError, fn -> Rational.divide(bad, r) end
      assert_raise FunctionClauseError, fn -> Rational.compare(r, bad) end
      assert_raise FunctionClauseError, fn -> Rational.compare(bad, r) end
      assert_raise FunctionClauseError, fn -> Rational.negate(bad) end
      assert_raise FunctionClauseError, fn -> Rational.reciprocal(bad) end
      assert_raise FunctionClauseError, fn -> Rational.zero?(bad) end
      assert_raise FunctionClauseError, fn -> Rational.integer?(bad) end
    end
  end
end
