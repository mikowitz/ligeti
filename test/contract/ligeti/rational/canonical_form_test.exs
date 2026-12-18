defmodule Ligeti.Rational.CanonicalFormContractTest do
  use Covenant.Case, component: "ligeti.rational", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Rational

  @tag obligation: "ligeti.rational.I4"
  property "every function returns a positive, reduced denominator" do
    check all n <- any_integer(),
              d <- nonzero_integer(),
              a <- rational(),
              b <- nonzero_rational() do
      results = [
        Rational.new!(n, d),
        Rational.new!(n),
        Rational.add(a, b),
        Rational.subtract(a, b),
        Rational.multiply(a, b),
        Rational.divide(a, b),
        Rational.negate(a),
        Rational.reciprocal(b)
      ]

      for r <- results do
        assert r.den > 0
        assert Integer.gcd(r.num, r.den) == 1
      end
    end
  end

  @tag obligation: "ligeti.rational.I4"
  property "zero is always 0/1" do
    check all a <- rational(), d <- nonzero_integer() do
      assert %{num: 0, den: 1} = Rational.new!(0, d)
      assert %{num: 0, den: 1} = Rational.subtract(a, a)
      assert %{num: 0, den: 1} = Rational.multiply(a, Rational.new!(0))
    end
  end

  @tag obligation: "ligeti.rational.I5"
  property "scaling numerator and denominator by the same factor gives an equal value" do
    check all n <- any_integer(), d <- nonzero_integer(), k <- nonzero_integer() do
      assert Rational.new!(n * k, d * k) == Rational.new!(n, d)
    end
  end

  @tag obligation: "ligeti.rational.I5"
  property "two values are == exactly when they are numerically equal" do
    check all a <- rational(), b <- rational() do
      structurally_equal = a == b
      numerically_equal = a.num * b.den == b.num * a.den

      assert structurally_equal == numerically_equal
    end
  end

  @tag obligation: "ligeti.rational.I5"
  test "equal and unequal examples" do
    assert Rational.new!(2, 4) == Rational.new!(-1, -2)
    assert Rational.new!(1, 2) != Rational.new!(1, 3)
  end
end
