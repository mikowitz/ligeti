defmodule Ligeti.Pitch.PitchContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.Accidental

  @steps [:c, :d, :e, :f, :g, :a, :b]

  @accidental_names [
    :double_flat,
    :three_quarters_flat,
    :flat,
    :quarter_flat,
    :natural,
    :quarter_sharp,
    :sharp,
    :three_quarters_sharp,
    :double_sharp
  ]

  @tag obligation: "ligeti.pitch.I4"
  property "new/3 builds a pitch from a step, an accidental name and any octave" do
    check all step <- member_of(@steps),
              name <- member_of(@accidental_names),
              octave <- any_integer() do
      {:ok, p} = Pitch.new(step, name, octave)

      assert p.step == step
      assert p.accidental == Accidental.new!(name)
      assert p.octave == octave
      assert Pitch.new!(step, name, octave) == p
    end
  end

  @tag obligation: "ligeti.pitch.I4"
  property "the accidental can be given as an Accidental" do
    check all step <- member_of(@steps), a <- accidental(), octave <- integer(-1..9) do
      assert Pitch.new(step, a, octave) == Pitch.new(step, Accidental.name(a), octave)
    end
  end

  @tag obligation: "ligeti.pitch.I4"
  property "new/2 builds a natural" do
    check all step <- member_of(@steps), octave <- any_integer() do
      assert Pitch.new(step, octave) == Pitch.new(step, :natural, octave)
      assert Pitch.new!(step, octave) == Pitch.new!(step, :natural, octave)
    end
  end

  @tag obligation: "ligeti.pitch.I5"
  test "an unknown step is an error, checked before the accidental" do
    assert Pitch.new(:h, :natural, 4) == {:error, :unknown_step}
    assert Pitch.new(:h, 4) == {:error, :unknown_step}
    assert Pitch.new(:h, :triple_sharp, 4) == {:error, :unknown_step}

    assert_raise ArgumentError, "cannot build Ligeti.Pitch, reason: :unknown_step", fn ->
      Pitch.new!(:h, 4)
    end
  end

  @tag obligation: "ligeti.pitch.I5"
  test "an unknown accidental name is an error" do
    assert Pitch.new(:c, :triple_sharp, 4) == {:error, :unknown_accidental}

    assert_raise ArgumentError, "cannot build Ligeti.Pitch, reason: :unknown_accidental", fn ->
      Pitch.new!(:c, :triple_sharp, 4)
    end
  end

  @tag obligation: "ligeti.pitch.I5"
  test "wrong argument types fail a guard" do
    assert_raise FunctionClauseError, fn -> Pitch.new("c", 4) end
    assert_raise FunctionClauseError, fn -> Pitch.new(:c, 4.0) end
    assert_raise FunctionClauseError, fn -> Pitch.new(:c, 1, 4) end
    assert_raise FunctionClauseError, fn -> Pitch.new!(:c, "4") end
  end
end
