defmodule Ligeti.Time.SplitContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.Duration

  @tag obligation: "ligeti.time.I11"
  property "parts sum to the input, are assignable within max_dots, and never grow" do
    check all n <- integer(1..100_000), max_dots <- integer(0..3) do
      duration = Duration.new!(n, 1024)
      parts = Duration.split(duration, max_dots: max_dots)

      allowed =
        for k <- -10..3, dots <- 0..max_dots, into: MapSet.new() do
          note_value(k, dots)
        end

      assert Enum.reduce(parts, Duration.new!(0), &Duration.add/2) == duration

      for part <- parts do
        assert part in allowed
      end

      for [a, b] <- Enum.chunk_every(parts, 2, 1, :discard) do
        assert Duration.compare(a, b) != :lt
      end
    end
  end

  @tag obligation: "ligeti.time.I12"
  property "an assignable duration within max_dots is its own single part" do
    check all k <- integer(-10..3), dots <- integer(0..3) do
      d = note_value(k, dots)

      assert Duration.split(d, max_dots: dots) == [d]
    end
  end

  @tag obligation: "ligeti.time.I12"
  test "zero has no parts" do
    assert Duration.split(Duration.new!(0)) == []
  end

  @tag obligation: "ligeti.time.I12"
  test "split examples" do
    assert Duration.split(Duration.new!(3, 8)) == [Duration.new!(1, 4), Duration.new!(1, 8)]
    assert Duration.split(Duration.new!(5, 8)) == [Duration.new!(1, 2), Duration.new!(1, 8)]

    assert Duration.split(Duration.new!(17, 1)) ==
             [Duration.new!(8), Duration.new!(8), Duration.new!(1)]

    assert Duration.split(Duration.new!(15, 16), max_dots: 2) ==
             [Duration.new!(7, 8), Duration.new!(1, 16)]

    assert Duration.split(Duration.new!(3, 2048), max_dots: 1) == [Duration.new!(3, 2048)]
  end

  @tag obligation: "ligeti.time.I12"
  test "each part leaves a remainder that can still be built" do
    # Longest-first would take 3/1024 and strand 1/2048.
    assert Duration.split(Duration.new!(7, 2048), max_dots: 1) ==
             [Duration.new!(1, 512), Duration.new!(3, 2048)]
  end

  @tag obligation: "ligeti.time.I13"
  property "a non-dyadic duration raises ArgumentError" do
    check all n <- map(nonzero_integer(), &abs/1), odd <- map(positive_integer(), &(2 * &1 + 1)) do
      duration = Duration.new!(n, odd)

      if duration.den > 1 do
        assert_raise ArgumentError, fn -> Duration.split(duration) end
      end
    end
  end

  @tag :only
  @tag obligation: "ligeti.time.I13"
  test "durations no parts can build raise ArgumentError" do
    assert_raise ArgumentError, fn -> Duration.split(Duration.new!(1, 3)) end
    assert_raise ArgumentError, fn -> Duration.split(Duration.new!(3, 5)) end
    assert_raise ArgumentError, fn -> Duration.split(Duration.new!(3, 2048)) end

    for max_dots <- 0..3 do
      assert_raise ArgumentError, fn ->
        Duration.split(Duration.new!(1, 2048), max_dots: max_dots)
      end
    end
  end
end
