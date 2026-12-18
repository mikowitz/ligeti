defmodule Ligeti.Rational.PrintingContractTest do
  use Covenant.Case, component: "ligeti.rational", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Rational

  @tag obligation: "ligeti.rational.I13"
  property "to_string is always num/den" do
    check all r <- rational() do
      assert to_string(r) == "#{r.num}/#{r.den}"
    end
  end

  @tag obligation: "ligeti.rational.I13"
  test "to_string examples" do
    assert to_string(Rational.new!(4, 2)) == "2/1"
    assert to_string(Rational.new!(0, 7)) == "0/1"
    assert to_string(Rational.new!(3, -8)) == "-3/8"
  end

  @tag obligation: "ligeti.rational.I14"
  property "inspect is #Ligeti.Rational<num/den>" do
    check all r <- rational() do
      assert inspect(r) == "#Ligeti.Rational<#{r.num}/#{r.den}>"
    end
  end

  @tag obligation: "ligeti.rational.I14"
  test "inspect examples" do
    assert inspect(Rational.new!(4, 2)) == "#Ligeti.Rational<2/1>"
    assert inspect(Rational.new!(3, -8)) == "#Ligeti.Rational<-3/8>"
  end
end
