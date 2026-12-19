defmodule Ligeti.Pitch.PrintingContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.{Accidental, Interval}

  # LilyPond's english-language accidental suffixes.
  @suffix %{
    double_flat: "ff",
    three_quarters_flat: "tqf",
    flat: "f",
    quarter_flat: "qf",
    natural: "",
    quarter_sharp: "qs",
    sharp: "s",
    three_quarters_sharp: "tqs",
    double_sharp: "ss"
  }

  @tag obligation: "ligeti.pitch.I21"
  property "a pitch prints as step, accidental suffix and octave" do
    check all p <- pitch() do
      expected = "#{p.step}#{@suffix[Accidental.name(p.accidental)]}#{p.octave}"

      assert to_string(p) == expected
      assert inspect(p) == "#Ligeti.Pitch<#{expected}>"
    end
  end

  @tag obligation: "ligeti.pitch.I21"
  test "pitch printing examples" do
    assert to_string(Pitch.new!(:c, :sharp, 4)) == "cs4"
    assert to_string(Pitch.new!(:e, :flat, 3)) == "ef3"
    assert to_string(Pitch.new!(:c, :double_sharp, 4)) == "css4"
    assert to_string(Pitch.new!(:c, :quarter_sharp, 4)) == "cqs4"
    assert to_string(Pitch.new!(:c, :three_quarters_flat, 4)) == "ctqf4"
    assert to_string(Pitch.new!(:b, :quarter_sharp, -1)) == "bqs-1"
    assert to_string(Pitch.new!(:c, 10)) == "c10"
    assert inspect(Pitch.new!(:c, :sharp, 4)) == "#Ligeti.Pitch<cs4>"
  end

  @tag obligation: "ligeti.pitch.I22"
  property "an accidental prints as its name" do
    check all a <- accidental() do
      name = Atom.to_string(Accidental.name(a))

      assert to_string(a) == name
      assert inspect(a) == "#Ligeti.Pitch.Accidental<#{name}>"
    end
  end

  @tag obligation: "ligeti.pitch.I22"
  test "accidental printing examples" do
    assert to_string(Accidental.new!(:sharp)) == "sharp"
    assert to_string(Accidental.new!(-1.5)) == "three_quarters_flat"
    assert inspect(Accidental.new!(:sharp)) == "#Ligeti.Pitch.Accidental<sharp>"
  end

  @tag obligation: "ligeti.pitch.I23"
  property "an interval prints a name that builds it again" do
    check all i <- interval() do
      name = to_string(i)

      assert Interval.new!(name) == i
      refute name =~ "~"
      assert inspect(i) == "#Ligeti.Pitch.Interval<#{name}>"
    end
  end

  @tag obligation: "ligeti.pitch.I23"
  test "interval printing examples" do
    for name <- [
          "+M3",
          "-m6",
          "+P8",
          "-P8",
          "+AA4",
          "+A1",
          "-A1",
          "+d2",
          "+P+4",
          "-m+6",
          "+P+1",
          "-P+1",
          "+M10",
          "P1"
        ] do
      assert to_string(Interval.new!(name)) == name
    end

    assert to_string(Interval.new!("M3")) == "+M3"
    assert to_string(Interval.new!("M~3")) == "+m+3"
    assert to_string(Interval.new!("-P1")) == "P1"
    assert to_string(Interval.new!(:major, 3)) == "+M3"
    assert inspect(Interval.new!("M3")) == "#Ligeti.Pitch.Interval<+M3>"
  end
end
