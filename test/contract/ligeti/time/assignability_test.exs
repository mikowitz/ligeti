defmodule Ligeti.Time.AssignabilityContractTest do
  use Covenant.Case, component: "ligeti.time", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Time.Duration

  @tag obligation: "ligeti.time.I9"
  property "every note value from a 1024th to a maxima, with any dots, is assignable" do
    check all d <- assignable_duration() do
      assert Duration.assignable?(d)
    end
  end

  @tag obligation: "ligeti.time.I9"
  property "every assignable duration is dyadic" do
    check all d <- one_of([duration(), assignable_duration()]) do
      if Duration.assignable?(d) do
        assert Duration.dyadic?(d)
      end
    end
  end

  @tag obligation: "ligeti.time.I10"
  test "assignable examples" do
    for {n, d, note} <- [
          {3, 2048, "dotted 1024th"},
          {1, 1024, "1024th"},
          {3, 8, "dotted quarter"},
          {2, 1, "breve"},
          {6, 1, "dotted longa"},
          {15, 1, "triple-dotted maxima"}
        ] do
      assert Duration.assignable?(Duration.new!(n, d)), "#{n}/#{d} (#{note})"
    end
  end

  @tag obligation: "ligeti.time.I10"
  test "not assignable examples" do
    for {n, d, why} <- [
          {1, 2048, "shorter than a 1024th"},
          {16, 1, "longer than a maxima"},
          {5, 8, "not a single dotted value"},
          {0, 1, "zero"},
          {1, 3, "not dyadic"},
          {3, 5, "not dyadic"}
        ] do
      refute Duration.assignable?(Duration.new!(n, d)), "#{n}/#{d} (#{why})"
    end
  end
end
