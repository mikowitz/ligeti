defmodule Ligeti.Time.PrintingContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.{Duration, Multiplier, Offset, Ratio}

  @tag obligation: "ligeti.time.I25"
  property "durations, offsets and multipliers print as num/den" do
    check all x <- one_of([duration(), offset(), multiplier()]) do
      assert to_string(x) == "#{x.num}/#{x.den}"
      assert inspect(x) == "##{inspect(x.__struct__)}<#{x.num}/#{x.den}>"
    end
  end

  @tag obligation: "ligeti.time.I25"
  test "printing examples" do
    assert to_string(Duration.new!(4, 2)) == "2/1"
    assert to_string(Duration.new!(0)) == "0/1"
    assert to_string(Offset.new!(-1, 4)) == "-1/4"
    assert to_string(Multiplier.new!(2, 3)) == "2/3"

    assert inspect(Duration.new!(4, 2)) == "#Ligeti.Time.Duration<2/1>"
    assert inspect(Offset.new!(-1, 4)) == "#Ligeti.Time.Offset<-1/4>"
    assert inspect(Multiplier.new!(2, 3)) == "#Ligeti.Time.Multiplier<2/3>"
  end

  @tag obligation: "ligeti.time.I26"
  property "ratios print as actual:normal" do
    check all r <- ratio() do
      assert to_string(r) == "#{r.actual}:#{r.normal}"
      assert inspect(r) == "#Ligeti.Time.Ratio<#{r.actual}:#{r.normal}>"
    end
  end

  @tag obligation: "ligeti.time.I26"
  test "ratio printing examples" do
    assert to_string(Ratio.new!(6, 4)) == "6:4"
    assert inspect(Ratio.new!(6, 4)) == "#Ligeti.Time.Ratio<6:4>"
  end
end
