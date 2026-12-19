defmodule Ligeti.Pitch.TranspositionContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.Interval

  @steps [:c, :d, :e, :f, :g, :a, :b]
  @staff_index %{c: 0, d: 1, e: 2, f: 3, g: 4, a: 5, b: 6}

  @tag obligation: "ligeti.pitch.I16"
  property "transposing by an interval keeps the spelling when the accidental fits" do
    check all p <- pitch(), i <- interval() do
      staff = 7 * p.octave + @staff_index[p.step] + Interval.steps(i)
      natural = Pitch.new!(Enum.at(@steps, Integer.mod(staff, 7)), Integer.floor_div(staff, 7))
      sounding = Pitch.number(p) + Interval.semitones(i)
      accidental_needed = sounding - Pitch.number(natural)

      if abs(accidental_needed) <= 2 do
        result = Pitch.transpose(p, i)

        assert result.step == natural.step
        assert result.octave == natural.octave
        assert Pitch.number(result) == sounding
        assert Interval.between(p, result) == i
        assert Pitch.transpose(result, Interval.negate(i)) == p
      end
    end
  end

  @tag obligation: "ligeti.pitch.I16"
  test "spelled transposition examples" do
    assert Pitch.transpose(Pitch.new!(:c, 4), Interval.new!("M3")) == Pitch.new!(:e, 4)

    assert Pitch.transpose(Pitch.new!(:c, :sharp, 4), Interval.new!("M3")) ==
             Pitch.new!(:e, :sharp, 4)

    assert Pitch.transpose(Pitch.new!(:c, 4), Interval.new!("-m6")) == Pitch.new!(:e, 3)

    assert Pitch.transpose(Pitch.new!(:c, :quarter_sharp, 4), Interval.new!("M3")) ==
             Pitch.new!(:e, :quarter_sharp, 4)

    assert Pitch.transpose(Pitch.new!(:c, 4), Interval.new!("m+3")) ==
             Pitch.new!(:e, :quarter_flat, 4)

    assert Pitch.transpose(Pitch.new!(:b, 3), Interval.new!("m2")) == Pitch.new!(:c, 4)
    assert Pitch.transpose(Pitch.new!(:c, 4), Interval.new!("-A1")) == Pitch.new!(:c, :flat, 4)
  end

  @tag obligation: "ligeti.pitch.I17"
  property "transposing by an interval falls back to the default spelling when the accidental does not fit" do
    check all p <- pitch(), i <- interval() do
      staff = 7 * p.octave + @staff_index[p.step] + Interval.steps(i)
      natural = Pitch.new!(Enum.at(@steps, Integer.mod(staff, 7)), Integer.floor_div(staff, 7))
      sounding = Pitch.number(p) + Interval.semitones(i)
      accidental_needed = sounding - Pitch.number(natural)

      if abs(accidental_needed) > 2 do
        assert Pitch.transpose(p, i) == Pitch.from_number!(sounding)

        assert Pitch.transpose(p, i, accidentals: :flats) ==
                 Pitch.from_number!(sounding, accidentals: :flats)
      end
    end
  end

  @tag obligation: "ligeti.pitch.I17"
  test "B sharp 3 up an augmented second would be C triple sharp" do
    b_sharp = Pitch.new!(:b, :sharp, 3)
    augmented_second = Interval.new!("A2")

    assert Pitch.transpose(b_sharp, augmented_second) == Pitch.new!(:e, :flat, 4)

    assert Pitch.transpose(b_sharp, augmented_second, accidentals: :sharps) ==
             Pitch.new!(:d, :sharp, 4)
  end

  @tag obligation: "ligeti.pitch.I18"
  property "transposing by a number respells by the default table" do
    check all p <- pitch(), half_steps <- integer(-100..100) do
      n = if rem(half_steps, 2) == 0, do: div(half_steps, 2), else: half_steps / 2
      sounding = Pitch.number(p) + n

      assert Pitch.transpose(p, n) == Pitch.from_number!(sounding)

      assert Pitch.transpose(p, n, accidentals: :sharps) ==
               Pitch.from_number!(sounding, accidentals: :sharps)

      assert Pitch.transpose(p, n, accidentals: :flats) ==
               Pitch.from_number!(sounding, accidentals: :flats)
    end
  end

  @tag obligation: "ligeti.pitch.I18"
  test "transposing by a number examples" do
    assert Pitch.transpose(Pitch.new!(:d, :flat, 4), 0) == Pitch.new!(:c, :sharp, 4)
    assert Pitch.transpose(Pitch.new!(:c, :sharp, 4), 2) == Pitch.new!(:e, :flat, 4)
    assert Pitch.transpose(Pitch.new!(:c, 4), -0.5) == Pitch.new!(:b, :quarter_sharp, 3)
    assert Pitch.transpose(Pitch.new!(:c, 4), 12) == Pitch.new!(:c, 5)
  end

  @tag obligation: "ligeti.pitch.I18"
  test "a number that is not a whole number of quarter tones raises" do
    assert_raise ArgumentError, fn -> Pitch.transpose(Pitch.new!(:c, 4), 0.3) end
  end
end
