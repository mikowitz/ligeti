defmodule Ligeti.Time.DurationContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.{Duration, Multiplier, Offset}

  @big Integer.pow(2, 100)

  @tag obligation: "ligeti.time.I1"
  property "new/2 and new!/2 build a canonical duration equal to n/d" do
    check all n <- map(any_integer(), &abs/1), d <- map(nonzero_integer(), &abs/1) do
      {:ok, duration} = Duration.new(n, d)

      assert duration.num * d == n * duration.den
      assert duration.den > 0
      assert Integer.gcd(duration.num, duration.den) == 1
      assert Duration.new!(n, d) == duration
    end
  end

  @tag obligation: "ligeti.time.I1"
  property "new/1 and new!/1 build n/1" do
    check all n <- map(any_integer(), &abs/1) do
      assert Duration.new(n) == Duration.new(n, 1)
      assert Duration.new!(n) == Duration.new!(n, 1)
    end
  end

  @tag obligation: "ligeti.time.I1"
  test "new/2 on degenerate inputs" do
    for {n, d, num, den} <- [
          {0, 5, 0, 1},
          {0, -5, 0, 1},
          {6, 4, 3, 2},
          {-6, -4, 3, 2},
          {@big, div(@big, 2), 2, 1}
        ] do
      assert {:ok, %{num: ^num, den: ^den}} = Duration.new(n, d)
    end
  end

  @tag obligation: "ligeti.time.I2"
  property "a zero denominator is an error, checked before the sign" do
    check all n <- any_integer() do
      assert Duration.new(n, 0) == {:error, :zero_denominator}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Time.Duration, reason: :zero_denominator",
                   fn -> Duration.new!(n, 0) end
    end
  end

  @tag obligation: "ligeti.time.I2"
  property "a negative value is an error" do
    check all n <- map(nonzero_integer(), &abs/1), d <- map(nonzero_integer(), &abs/1) do
      assert Duration.new(-n, d) == {:error, :negative}
      assert Duration.new(n, -d) == {:error, :negative}
      assert Duration.new(-n) == {:error, :negative}

      assert_raise ArgumentError, "cannot build Ligeti.Time.Duration, reason: :negative", fn ->
        Duration.new!(-n, d)
      end
    end
  end

  @tag obligation: "ligeti.time.I2"
  property "non-integer arguments raise FunctionClauseError" do
    check all bad <- one_of([float(), string(:printable)]) do
      assert_raise FunctionClauseError, fn -> Duration.new(bad) end
      assert_raise FunctionClauseError, fn -> Duration.new!(bad) end
      assert_raise FunctionClauseError, fn -> Duration.new(bad, 1) end
      assert_raise FunctionClauseError, fn -> Duration.new(1, bad) end
      assert_raise FunctionClauseError, fn -> Duration.new(bad, 0) end
      assert_raise FunctionClauseError, fn -> Duration.new!(bad, 1) end
      assert_raise FunctionClauseError, fn -> Duration.new!(1, bad) end
    end
  end

  @tag obligation: "ligeti.time.I3"
  property "add is the sum of fractions" do
    check all a <- map(any_integer(), &abs/1),
              b <- map(nonzero_integer(), &abs/1),
              c <- map(any_integer(), &abs/1),
              d <- map(nonzero_integer(), &abs/1) do
      assert Duration.add(Duration.new!(a, b), Duration.new!(c, d)) ==
               Duration.new!(a * d + c * b, b * d)
    end
  end

  @tag obligation: "ligeti.time.I3"
  property "0 is the identity of add" do
    check all x <- duration() do
      assert Duration.add(x, Duration.new!(0)) == x
    end
  end

  @tag obligation: "ligeti.time.I4"
  property "subtract undoes add, and raises rather than going below zero" do
    check all x <- duration(), y <- duration() do
      x_at_least_y = x.num * y.den >= y.num * x.den

      if x_at_least_y do
        assert Duration.add(Duration.subtract(x, y), y) == x
      else
        assert_raise ArgumentError, fn -> Duration.subtract(x, y) end
      end
    end
  end

  @tag obligation: "ligeti.time.I4"
  test "subtracting a duration from itself gives zero" do
    assert Duration.subtract(Duration.new!(3, 8), Duration.new!(3, 8)) == Duration.new!(0)
  end

  @tag obligation: "ligeti.time.I5"
  property "multiply scales by a multiplier" do
    check all d <- duration(), m <- multiplier() do
      assert Duration.multiply(d, m) == Duration.new!(d.num * m.num, d.den * m.den)
    end
  end

  @tag obligation: "ligeti.time.I5"
  property "the multiplier 1 is the identity" do
    check all d <- duration() do
      assert Duration.multiply(d, Multiplier.new!(1)) == d
    end
  end

  @tag obligation: "ligeti.time.I6"
  property "compare/2 orders by numeric value" do
    check all a <- duration(), b <- duration() do
      difference = a.num * b.den - b.num * a.den

      expected =
        cond do
          difference < 0 -> :lt
          difference > 0 -> :gt
          true -> :eq
        end

      assert Duration.compare(a, b) == expected
    end
  end

  @tag obligation: "ligeti.time.I6"
  property "Enum.sort(list, Duration) sorts ascending" do
    check all list <- list_of(duration()) do
      sorted = Enum.sort(list, Duration)

      for [a, b] <- Enum.chunk_every(sorted, 2, 1, :discard) do
        assert a.num * b.den <= b.num * a.den
      end

      assert Enum.sort(sorted) == Enum.sort(list)
    end
  end

  @tag obligation: "ligeti.time.I6"
  property "zero? is true exactly for 0" do
    check all d <- duration() do
      assert Duration.zero?(d) == (d == Duration.new!(0))
    end
  end

  @tag obligation: "ligeti.time.I7"
  property "a power-of-two denominator is dyadic" do
    check all n <- map(any_integer(), &abs/1), k <- integer(0..64) do
      assert Duration.dyadic?(Duration.new!(n, Integer.pow(2, k)))
    end
  end

  @tag obligation: "ligeti.time.I7"
  property "a denominator with an odd factor is not dyadic" do
    check all odd <- map(positive_integer(), &(2 * &1 + 1)), k <- integer(0..64) do
      refute Duration.dyadic?(Duration.new!(1, odd * Integer.pow(2, k)))
    end
  end

  @tag obligation: "ligeti.time.I8"
  property "operands of the wrong type raise FunctionClauseError" do
    check all d <- duration(), o <- offset(), m <- multiplier(), i <- any_integer() do
      assert_raise FunctionClauseError, fn -> Duration.add(d, i) end
      assert_raise FunctionClauseError, fn -> Duration.add(d, m) end
      assert_raise FunctionClauseError, fn -> Duration.add(d, o) end
      assert_raise FunctionClauseError, fn -> Duration.subtract(d, i) end
      assert_raise FunctionClauseError, fn -> Duration.subtract(d, o) end
      assert_raise FunctionClauseError, fn -> Duration.multiply(d, d) end
      assert_raise FunctionClauseError, fn -> Duration.multiply(d, i) end
      assert_raise FunctionClauseError, fn -> Duration.multiply(m, d) end
      assert_raise FunctionClauseError, fn -> Duration.compare(d, o) end
      assert_raise FunctionClauseError, fn -> Duration.zero?(i) end
      assert_raise FunctionClauseError, fn -> Duration.dyadic?(i) end
      assert_raise FunctionClauseError, fn -> Duration.assignable?(i) end
      assert_raise FunctionClauseError, fn -> Duration.split(i) end
    end
  end
end
