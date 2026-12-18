defmodule Ligeti.Time.OffsetContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.{Duration, Offset}

  @tag obligation: "ligeti.time.I14"
  property "new/2 and new!/2 build a canonical offset of any sign" do
    check all n <- any_integer(), d <- nonzero_integer() do
      {:ok, offset} = Offset.new(n, d)

      assert offset.num * d == n * offset.den
      assert offset.den > 0
      assert Integer.gcd(offset.num, offset.den) == 1
      assert Offset.new!(n, d) == offset
    end
  end

  @tag obligation: "ligeti.time.I14"
  property "new/1 and new!/1 build n/1" do
    check all n <- any_integer() do
      assert Offset.new(n) == Offset.new(n, 1)
      assert Offset.new!(n) == Offset.new!(n, 1)
    end
  end

  @tag obligation: "ligeti.time.I14"
  property "a zero denominator is an error" do
    check all n <- any_integer() do
      assert Offset.new(n, 0) == {:error, :zero_denominator}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Time.Offset, reason: :zero_denominator",
                   fn -> Offset.new!(n, 0) end
    end
  end

  @tag obligation: "ligeti.time.I14"
  property "arguments that are neither integers nor durations raise FunctionClauseError" do
    check all bad <- one_of([float(), string(:printable), offset()]) do
      assert_raise FunctionClauseError, fn -> Offset.new(bad) end
      assert_raise FunctionClauseError, fn -> Offset.new!(bad) end
      assert_raise FunctionClauseError, fn -> Offset.new(bad, 1) end
      assert_raise FunctionClauseError, fn -> Offset.new(1, bad) end
      assert_raise FunctionClauseError, fn -> Offset.new(bad, 0) end
      assert_raise FunctionClauseError, fn -> Offset.new!(bad, 1) end
    end
  end

  @tag obligation: "ligeti.time.I15"
  property "new/1 turns a duration into a position" do
    check all d <- duration() do
      assert Offset.new(d) == {:ok, Offset.add(Offset.new!(0), d)}
      assert Offset.new!(d) == Offset.add(Offset.new!(0), d)
    end
  end

  @tag obligation: "ligeti.time.I16"
  property "add moves a position later by the sum of fractions" do
    check all a <- any_integer(),
              b <- nonzero_integer(),
              c <- map(any_integer(), &abs/1),
              d <- map(nonzero_integer(), &abs/1) do
      assert Offset.add(Offset.new!(a, b), Duration.new!(c, d)) ==
               Offset.new!(a * d + c * b, b * d)
    end
  end

  @tag obligation: "ligeti.time.I16"
  property "subtract undoes add" do
    check all o <- offset(), d <- duration() do
      assert Offset.subtract(Offset.add(o, d), d) == o
    end
  end

  @tag obligation: "ligeti.time.I16"
  test "subtract can cross zero" do
    assert Offset.subtract(Offset.new!(0), Duration.new!(1, 4)) == Offset.new!(-1, 4)
  end

  @tag obligation: "ligeti.time.I17"
  property "difference is the duration between two positions" do
    check all o <- offset(), d <- duration() do
      assert Offset.difference(Offset.add(o, d), o) == d
    end
  end

  @tag obligation: "ligeti.time.I17"
  property "difference raises when the first position is before the second" do
    check all o <- offset(), d <- positive_duration() do
      assert_raise ArgumentError, fn -> Offset.difference(o, Offset.add(o, d)) end
    end
  end

  @tag obligation: "ligeti.time.I18"
  property "compare/2 orders by numeric value" do
    check all a <- offset(), b <- offset() do
      difference = a.num * b.den - b.num * a.den

      expected =
        cond do
          difference < 0 -> :lt
          difference > 0 -> :gt
          true -> :eq
        end

      assert Offset.compare(a, b) == expected
    end
  end

  @tag obligation: "ligeti.time.I18"
  property "Enum.sort(list, Offset) sorts ascending" do
    check all list <- list_of(offset()) do
      sorted = Enum.sort(list, Offset)

      for [a, b] <- Enum.chunk_every(sorted, 2, 1, :discard) do
        assert a.num * b.den <= b.num * a.den
      end

      assert Enum.sort(sorted) == Enum.sort(list)
    end
  end

  @tag obligation: "ligeti.time.I18"
  test "negative offsets sort before zero" do
    list = [Offset.new!(1, 4), Offset.new!(-1, 2), Offset.new!(0), Offset.new!(-1, 8)]

    assert Enum.sort(list, Offset) ==
             [Offset.new!(-1, 2), Offset.new!(-1, 8), Offset.new!(0), Offset.new!(1, 4)]
  end

  @tag obligation: "ligeti.time.I19"
  property "operands of the wrong type raise FunctionClauseError" do
    check all o <- offset(), d <- duration(), i <- any_integer() do
      assert_raise FunctionClauseError, fn -> Offset.add(o, o) end
      assert_raise FunctionClauseError, fn -> Offset.add(o, i) end
      assert_raise FunctionClauseError, fn -> Offset.add(d, d) end
      assert_raise FunctionClauseError, fn -> Offset.subtract(o, o) end
      assert_raise FunctionClauseError, fn -> Offset.subtract(o, i) end
      assert_raise FunctionClauseError, fn -> Offset.difference(o, d) end
      assert_raise FunctionClauseError, fn -> Offset.difference(d, o) end
      assert_raise FunctionClauseError, fn -> Offset.compare(o, d) end
      assert_raise FunctionClauseError, fn -> Duration.add(d, o) end
      assert_raise FunctionClauseError, fn -> Duration.subtract(d, o) end
    end
  end
end
