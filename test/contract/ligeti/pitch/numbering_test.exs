defmodule Ligeti.Pitch.NumberingContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.Accidental

  # Semitones from C to each natural step.
  @naturals %{c: 0, d: 2, e: 4, f: 5, g: 7, a: 9, b: 11}

  # The default spelling of 0 to 11.5 in octave 4.
  @default_spelling [
    {0, :c, :natural},
    {0.5, :c, :quarter_sharp},
    {1, :c, :sharp},
    {1.5, :d, :quarter_flat},
    {2, :d, :natural},
    {2.5, :d, :quarter_sharp},
    {3, :e, :flat},
    {3.5, :e, :quarter_flat},
    {4, :e, :natural},
    {4.5, :e, :quarter_sharp},
    {5, :f, :natural},
    {5.5, :f, :quarter_sharp},
    {6, :f, :sharp},
    {6.5, :g, :quarter_flat},
    {7, :g, :natural},
    {7.5, :g, :quarter_sharp},
    {8, :a, :flat},
    {8.5, :a, :quarter_flat},
    {9, :a, :natural},
    {9.5, :a, :quarter_sharp},
    {10, :b, :flat},
    {10.5, :b, :quarter_flat},
    {11, :b, :natural},
    {11.5, :b, :quarter_sharp}
  ]

  @tag obligation: "ligeti.pitch.I6"
  property "number is 12 * (octave - 4) + natural + accidental, an integer unless a quarter tone" do
    check all p <- pitch() do
      expected = 12 * (p.octave - 4) + @naturals[p.step] + Accidental.semitones(p.accidental)

      assert Pitch.number(p) === expected
    end
  end

  @tag obligation: "ligeti.pitch.I6"
  test "number examples" do
    assert Pitch.number(Pitch.new!(:c, 4)) === 0
    assert Pitch.number(Pitch.new!(:b, :sharp, 3)) === 0
    assert Pitch.number(Pitch.new!(:c, :flat, 4)) === -1
    assert Pitch.number(Pitch.new!(:c, :quarter_sharp, 4)) === 0.5
    assert Pitch.number(Pitch.new!(:a, 4)) === 9
    assert Pitch.number(Pitch.new!(:c, 5)) === 12
    assert Pitch.number(Pitch.new!(:c, 3)) === -12
    assert Pitch.number(Pitch.new!(:b, :three_quarters_flat, 3)) === -2.5
  end

  @tag obligation: "ligeti.pitch.I7"
  property "from_number spells by the default table in every octave" do
    check all {number_in_octave, step, accidental} <- member_of(@default_spelling),
              octave <- integer(-5..15) do
      n = 12 * (octave - 4) + number_in_octave

      assert Pitch.from_number(n) == Pitch.new(step, accidental, octave)
      assert Pitch.from_number!(n) == Pitch.new!(step, accidental, octave)
      assert Pitch.from_number(n, []) == Pitch.from_number(n)
    end
  end

  @tag obligation: "ligeti.pitch.I7"
  property "from_number gives back the number" do
    check all half_steps <- integer(-400..400) do
      n = if rem(half_steps, 2) == 0, do: div(half_steps, 2), else: half_steps / 2

      assert Pitch.number(Pitch.from_number!(n)) === n
    end
  end

  @tag obligation: "ligeti.pitch.I7"
  test "from_number examples below middle C and at octave edges" do
    assert Pitch.from_number!(-0.5) == Pitch.new!(:b, :quarter_sharp, 3)
    assert Pitch.from_number!(-1) == Pitch.new!(:b, 3)
    assert Pitch.from_number!(11.5) == Pitch.new!(:b, :quarter_sharp, 4)
    assert Pitch.from_number!(12) == Pitch.new!(:c, 5)
    # a whole-number float is accepted
    assert Pitch.from_number!(1.0) == Pitch.new!(:c, :sharp, 4)
  end

  @tag obligation: "ligeti.pitch.I7"
  property "a float that is not a whole number of quarter tones is an error" do
    check all f <- float(min: -1000.0, max: 1000.0),
              f * 2 != Float.round(f * 2) do
      assert Pitch.from_number(f) == {:error, :not_quarter_tone}

      assert_raise ArgumentError, "cannot build Ligeti.Pitch, reason: :not_quarter_tone", fn ->
        Pitch.from_number!(f)
      end
    end
  end

  @tag obligation: "ligeti.pitch.I7"
  test "a non-number fails a guard" do
    assert_raise FunctionClauseError, fn -> Pitch.from_number("1") end
  end

  @tag obligation: "ligeti.pitch.I8"
  property "accidentals: :sharps spells with natural or raised accidentals" do
    check all half_steps <- integer(-400..400) do
      n = if rem(half_steps, 2) == 0, do: div(half_steps, 2), else: half_steps / 2
      p = Pitch.from_number!(n, accidentals: :sharps)

      assert Pitch.number(p) === n

      assert Accidental.name(p.accidental) in [
               :natural,
               :quarter_sharp,
               :sharp,
               :three_quarters_sharp
             ]
    end
  end

  @tag obligation: "ligeti.pitch.I8"
  property "accidentals: :flats spells with natural or lowered accidentals" do
    check all half_steps <- integer(-400..400) do
      n = if rem(half_steps, 2) == 0, do: div(half_steps, 2), else: half_steps / 2
      p = Pitch.from_number!(n, accidentals: :flats)

      assert Pitch.number(p) === n

      assert Accidental.name(p.accidental) in [
               :natural,
               :quarter_flat,
               :flat,
               :three_quarters_flat
             ]
    end
  end

  @tag obligation: "ligeti.pitch.I8"
  test "sharps and flats examples" do
    assert Pitch.from_number!(1.5, accidentals: :sharps) ==
             Pitch.new!(:c, :three_quarters_sharp, 4)

    assert Pitch.from_number!(3, accidentals: :sharps) == Pitch.new!(:d, :sharp, 4)
    assert Pitch.from_number!(4.5, accidentals: :sharps) == Pitch.new!(:e, :quarter_sharp, 4)
    assert Pitch.from_number!(0.5, accidentals: :flats) == Pitch.new!(:d, :three_quarters_flat, 4)
    assert Pitch.from_number!(1, accidentals: :flats) == Pitch.new!(:d, :flat, 4)
    assert Pitch.from_number!(4.5, accidentals: :flats) == Pitch.new!(:f, :quarter_flat, 4)
    assert Pitch.from_number!(11.5, accidentals: :flats) == Pitch.new!(:c, :quarter_flat, 5)
  end

  @tag obligation: "ligeti.pitch.I9"
  property "enharmonic? compares numbers" do
    check all a <- pitch(), b <- pitch() do
      assert Pitch.enharmonic?(a, b) == (Pitch.number(a) == Pitch.number(b))
    end
  end

  @tag obligation: "ligeti.pitch.I9"
  property "a pitch is enharmonic with its default spelling" do
    check all p <- pitch() do
      assert Pitch.enharmonic?(p, Pitch.from_number!(Pitch.number(p)))
    end
  end

  @tag obligation: "ligeti.pitch.I9"
  test "B sharp 3 and C4 are enharmonic but not equal" do
    b_sharp = Pitch.new!(:b, :sharp, 3)
    c = Pitch.new!(:c, 4)

    assert Pitch.enharmonic?(b_sharp, c)
    assert b_sharp != c
    refute Pitch.enharmonic?(c, Pitch.new!(:c, :quarter_sharp, 4))
  end
end
