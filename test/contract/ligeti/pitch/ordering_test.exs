defmodule Ligeti.Pitch.OrderingContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.Interval

  @staff_index %{c: 0, d: 1, e: 2, f: 3, g: 4, a: 5, b: 6}

  @tag obligation: "ligeti.pitch.I19"
  property "pitches compare by number, then by staff position" do
    check all a <- pitch(),
              b <- one_of([pitch(), map(pitch(), &Pitch.from_number!(Pitch.number(&1)))]) do
      staff_a = 7 * a.octave + @staff_index[a.step]
      staff_b = 7 * b.octave + @staff_index[b.step]

      expected =
        cond do
          Pitch.number(a) < Pitch.number(b) -> :lt
          Pitch.number(a) > Pitch.number(b) -> :gt
          staff_a < staff_b -> :lt
          staff_a > staff_b -> :gt
          true -> :eq
        end

      same_order? = Pitch.compare(a, b) == :eq
      equal? = a == b

      assert Pitch.compare(a, b) == expected
      assert same_order? == equal?
    end
  end

  @tag obligation: "ligeti.pitch.I19"
  property "a pitch compares against its own default spelling by staff position" do
    check all p <- pitch() do
      respelled = Pitch.from_number!(Pitch.number(p))
      staff_p = 7 * p.octave + @staff_index[p.step]
      staff_respelled = 7 * respelled.octave + @staff_index[respelled.step]

      expected =
        cond do
          staff_p < staff_respelled -> :lt
          staff_p > staff_respelled -> :gt
          true -> :eq
        end

      assert Pitch.compare(p, respelled) == expected
    end
  end

  @tag obligation: "ligeti.pitch.I19"
  test "ordering examples" do
    b_sharp3 = Pitch.new!(:b, :sharp, 3)
    c4 = Pitch.new!(:c, 4)
    c_sharp4 = Pitch.new!(:c, :sharp, 4)
    d_flat4 = Pitch.new!(:d, :flat, 4)
    e4 = Pitch.new!(:e, 4)

    assert Pitch.compare(b_sharp3, c4) == :lt
    assert Pitch.compare(c4, b_sharp3) == :gt
    assert Pitch.compare(c_sharp4, d_flat4) == :lt
    assert Pitch.compare(c4, Pitch.new!(:c, 4)) == :eq

    assert Enum.sort([e4, d_flat4, c4, c_sharp4, b_sharp3], Pitch) == [
             b_sharp3,
             c4,
             c_sharp4,
             d_flat4,
             e4
           ]
  end

  @tag obligation: "ligeti.pitch.I20"
  property "intervals compare by semitones, then steps" do
    check all i <- interval(), j <- interval() do
      expected =
        cond do
          Interval.semitones(i) < Interval.semitones(j) -> :lt
          Interval.semitones(i) > Interval.semitones(j) -> :gt
          Interval.steps(i) < Interval.steps(j) -> :lt
          Interval.steps(i) > Interval.steps(j) -> :gt
          true -> :eq
        end

      same_order? = Interval.compare(i, j) == :eq
      equal? = i == j

      assert Interval.compare(i, j) == expected
      assert same_order? == equal?
    end
  end

  @tag obligation: "ligeti.pitch.I20"
  test "interval ordering examples" do
    augmented_fourth = Interval.new!("A4")
    diminished_fifth = Interval.new!("d5")

    assert Interval.compare(augmented_fourth, diminished_fifth) == :lt
    assert Interval.compare(Interval.new!("-M3"), Interval.new!("P1")) == :lt

    assert Enum.sort(
             [Interval.new!("P5"), diminished_fifth, augmented_fourth, Interval.new!("m+3")],
             Interval
           ) ==
             [Interval.new!("m+3"), augmented_fourth, diminished_fifth, Interval.new!("P5")]
  end
end
