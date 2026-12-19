defmodule Ligeti.Pitch.AccidentalContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch.Accidental

  @names [
    double_flat: -2,
    three_quarters_flat: -1.5,
    flat: -1,
    quarter_flat: -0.5,
    natural: 0,
    quarter_sharp: 0.5,
    sharp: 1,
    three_quarters_sharp: 1.5,
    double_sharp: 2
  ]

  @tag obligation: "ligeti.pitch.I1"
  property "new/2 and new!/2 build a canonical accidental equal to n/d semitones" do
    check all half_steps <- integer(-4..4), k <- positive_integer() do
      # half_steps/2 semitones, with numerator and denominator scaled by k
      n = half_steps * k
      d = 2 * k
      {:ok, a} = Accidental.new(n, d)

      assert a.num * d == n * a.den
      assert a.den > 0
      assert Integer.gcd(a.num, a.den) == 1
      assert Accidental.new!(n, d) == a
      assert Accidental.new(-n, -d) == {:ok, a}
    end
  end

  @tag obligation: "ligeti.pitch.I1"
  property "new/1 takes whole semitones as integers and quarter tones as floats" do
    check all half_steps <- integer(-4..4) do
      assert Accidental.new(half_steps / 2) == Accidental.new(half_steps, 2)
      assert Accidental.new!(half_steps / 2) == Accidental.new!(half_steps, 2)
    end

    check all n <- integer(-2..2) do
      assert Accidental.new(n) == Accidental.new(n, 1)
      assert Accidental.new!(n) == Accidental.new!(n, 1)
    end
  end

  @tag obligation: "ligeti.pitch.I2"
  test "the nine accidentals are built by name" do
    for {name, semitones} <- @names do
      assert Accidental.new(name) == Accidental.new(semitones)
      assert Accidental.new!(name) == Accidental.new!(semitones)
      assert Accidental.name(Accidental.new!(name)) == name
    end
  end

  @tag obligation: "ligeti.pitch.I2"
  test "semitones/1 is an integer for whole semitones and a float for quarter tones" do
    for {name, semitones} <- @names do
      assert Accidental.semitones(Accidental.new!(name)) === semitones
    end
  end

  @tag obligation: "ligeti.pitch.I2"
  property "every accidental has a name and semitones that rebuild it" do
    check all a <- accidental() do
      assert Accidental.new!(Accidental.name(a)) == a
      assert Accidental.new!(Accidental.semitones(a)) == a
    end
  end

  @tag obligation: "ligeti.pitch.I3"
  property "a zero denominator is an error, checked first" do
    check all n <- any_integer() do
      assert Accidental.new(n, 0) == {:error, :zero_denominator}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Pitch.Accidental, reason: :zero_denominator",
                   fn -> Accidental.new!(n, 0) end
    end
  end

  @tag obligation: "ligeti.pitch.I3"
  property "a value that is not a whole number of quarter tones is an error, checked before the range" do
    check all n <- any_integer(),
              d <- integer(3..1000),
              rem(2 * n, d) != 0 do
      assert Accidental.new(n, d) == {:error, :not_quarter_tone}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Pitch.Accidental, reason: :not_quarter_tone",
                   fn -> Accidental.new!(n, d) end
    end
  end

  @tag obligation: "ligeti.pitch.I3"
  test "floats that are not quarter tones are errors" do
    assert Accidental.new(0.3) == {:error, :not_quarter_tone}
    assert Accidental.new(1.25) == {:error, :not_quarter_tone}
    # out of range too, but the quarter-tone check comes first
    assert Accidental.new(5.25) == {:error, :not_quarter_tone}
  end

  @tag obligation: "ligeti.pitch.I3"
  property "a value beyond a double sharp or flat is an error" do
    check all half_steps <- filter(any_integer(), &(abs(&1) > 4)) do
      assert Accidental.new(half_steps, 2) == {:error, :out_of_range}

      assert_raise ArgumentError,
                   "cannot build Ligeti.Pitch.Accidental, reason: :out_of_range",
                   fn -> Accidental.new!(half_steps, 2) end
    end
  end

  @tag obligation: "ligeti.pitch.I3"
  test "out-of-range examples" do
    assert Accidental.new(3) == {:error, :out_of_range}
    assert Accidental.new(-3) == {:error, :out_of_range}
    assert Accidental.new(2.5) == {:error, :out_of_range}
    assert Accidental.new(-5, 2) == {:error, :out_of_range}
  end

  @tag obligation: "ligeti.pitch.I3"
  test "an unknown name is an error" do
    assert Accidental.new(:triple_sharp) == {:error, :unknown_accidental}

    assert_raise ArgumentError,
                 "cannot build Ligeti.Pitch.Accidental, reason: :unknown_accidental",
                 fn -> Accidental.new!(:triple_sharp) end
  end

  @tag obligation: "ligeti.pitch.I3"
  test "wrong argument types fail a guard" do
    assert_raise FunctionClauseError, fn -> Accidental.new("sharp") end
    assert_raise FunctionClauseError, fn -> Accidental.new(1, 2.0) end
    assert_raise FunctionClauseError, fn -> Accidental.new!("sharp") end
  end
end
