defmodule Ligeti.Rational.OrderingContractTest do
  use Covenant.Case, component: "ligeti.rational", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Rational

  @tag obligation: "ligeti.rational.I12"
  property "compare/2 orders by numeric value" do
    check all a <- rational(), b <- rational() do
      difference = a.num * b.den - b.num * a.den

      expected =
        cond do
          difference < 0 -> :lt
          difference > 0 -> :gt
          true -> :eq
        end

      assert Rational.compare(a, b) == expected
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "compare/2 is :eq exactly when the values are ==" do
    check all a <- rational(), b <- rational() do
      compares_equal = Rational.compare(a, b) == :eq
      structurally_equal = a == b

      assert compares_equal == structurally_equal
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "swapping the arguments swaps :lt and :gt" do
    check all a <- rational(), b <- rational() do
      a_before_b = Rational.compare(a, b) == :lt
      b_after_a = Rational.compare(b, a) == :gt

      assert a_before_b == b_after_a
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "compare/2 is transitive" do
    check all a <- rational(), b <- rational(), c <- rational() do
      if Rational.compare(a, b) == :lt and Rational.compare(b, c) == :lt do
        assert Rational.compare(a, c) == :lt
      end
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "compare/2 agrees with integer order" do
    check all m <- any_integer(), n <- any_integer() do
      expected =
        cond do
          m < n -> :lt
          m > n -> :gt
          true -> :eq
        end

      assert Rational.compare(Rational.new!(m), Rational.new!(n)) == expected
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "adding the same value to both sides keeps their order" do
    check all a <- rational(), b <- rational(), c <- rational() do
      assert Rational.compare(Rational.add(a, c), Rational.add(b, c)) == Rational.compare(a, b)
    end
  end

  @tag obligation: "ligeti.rational.I12"
  property "Enum.sort(list, Ligeti.Rational) sorts ascending" do
    check all list <- list_of(rational()) do
      sorted = Enum.sort(list, Rational)

      for [a, b] <- Enum.chunk_every(sorted, 2, 1, :discard) do
        assert a.num * b.den <= b.num * a.den
      end

      assert Enum.sort(sorted) == Enum.sort(list)
    end
  end
end
