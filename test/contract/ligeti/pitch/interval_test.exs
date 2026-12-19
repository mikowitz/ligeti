defmodule Ligeti.Pitch.IntervalContractTest do
  use Covenant.Case, component: "ligeti.pitch", async: true
  use ExUnitProperties

  import Ligeti.Generators

  alias Ligeti.Pitch
  alias Ligeti.Pitch.Interval

  # Position of each step on the staff within an octave.
  @staff_index %{c: 0, d: 1, e: 2, f: 3, g: 4, a: 5, b: 6}

  # {name, steps, semitones}
  @named [
    {"P1", 0, 0},
    {"M3", 2, 4},
    {"+M3", 2, 4},
    {"-m6", -5, -8},
    {"+P8", 7, 12},
    {"-P8", -7, -12},
    {"+AA4", 3, 7},
    {"+d5", 4, 6},
    {"+M10", 9, 16},
    {"+A1", 0, 1},
    {"-A1", 0, -1},
    {"+d2", 1, 0},
    {"+dd2", 1, -1},
    {"+P+1", 0, 0.5},
    {"-P+1", 0, -0.5},
    {"+m+3", 2, 3.5},
    {"+P+4", 3, 5.5},
    {"-m+6", -5, -8.5},
    {"+ddd+3", 2, 0.5},
    {"-dddd+3", -2, 0.5}
  ]

  @tag obligation: "ligeti.pitch.I10"
  test "new builds an interval from its name" do
    for {name, steps, semitones} <- @named do
      assert {:ok, i} = Interval.new(name)
      assert Interval.new!(name) == i
      assert Interval.steps(i) == steps, "steps of #{name}"
      assert Interval.semitones(i) === semitones, "semitones of #{name}"
    end
  end

  @tag obligation: "ligeti.pitch.I10"
  test "~ takes a half semitone away" do
    assert Interval.new!("M~3") == Interval.new!("m+3")
    assert Interval.new!("+P~5") == Interval.new!("d+5")
    assert Interval.new!("A~1") == Interval.new!("P+1")
    # a unison made smaller than nothing turns downward
    assert Interval.new!("+P~1") == Interval.new!("-P+1")
  end

  @tag obligation: "ligeti.pitch.I10"
  test "a missing sign means up, and the perfect unison has no direction" do
    assert Interval.new!("M3") == Interval.new!("+M3")
    assert Interval.new!("-P1") == Interval.new!("P1")
    assert Interval.new!("+P1") == Interval.new!("P1")
  end

  @tag obligation: "ligeti.pitch.I10"
  property "the struct holds integer steps and canonical semitones" do
    check all i <- interval() do
      assert is_integer(i.steps)
      assert i.den in [1, 2]
      assert Integer.gcd(i.num, i.den) == 1
    end
  end

  @tag obligation: "ligeti.pitch.I11"
  test "new/2 builds the same interval as its name" do
    assert Interval.new(:major, 3) == Interval.new("M3")
    assert Interval.new!(:minor, -6) == Interval.new!("-m6")
    assert Interval.new!(:perfect, 1) == Interval.new!("P1")
    assert Interval.new!(:perfect, -1) == Interval.new!("P1")
    assert Interval.new!(:perfect, 8) == Interval.new!("P8")
    assert Interval.new!(:major, 10) == Interval.new!("M10")
    assert Interval.new!({:augmented, 2}, 4) == Interval.new!("+AA4")
    assert Interval.new!({:diminished, 2}, 7) == Interval.new!("dd7")
    assert Interval.new!(:augmented, -1) == Interval.new!("-A1")
  end

  @tag obligation: "ligeti.pitch.I11"
  test ":augmented and :diminished mean one degree" do
    assert Interval.new!(:augmented, 4) == Interval.new!({:augmented, 1}, 4)
    assert Interval.new!(:diminished, 5) == Interval.new!({:diminished, 1}, 5)
  end

  @tag obligation: "ligeti.pitch.I12"
  test "strings outside the name grammar are invalid names" do
    for name <- ["", "M", "3", "X3", "+-M3", "M3+", "Mm3", "+M+~3", "M 3", "aug3", "m-3", "MM3"] do
      assert Interval.new(name) == {:error, :invalid_name}, inspect(name)
    end

    assert_raise ArgumentError, "cannot build Ligeti.Pitch.Interval, reason: :invalid_name", fn ->
      Interval.new!("M3+")
    end
  end

  @tag obligation: "ligeti.pitch.I12"
  test "a number of zero is an error, checked before the quality" do
    assert Interval.new("P0") == {:error, :zero_number}
    assert Interval.new("M0") == {:error, :zero_number}
    assert Interval.new(:perfect, 0) == {:error, :zero_number}
    assert Interval.new(:major, 0) == {:error, :zero_number}

    assert_raise ArgumentError, "cannot build Ligeti.Pitch.Interval, reason: :zero_number", fn ->
      Interval.new!(:perfect, 0)
    end
  end

  @tag obligation: "ligeti.pitch.I12"
  test "a quality the number cannot have is an error" do
    for name <- ["P3", "M5", "m1", "M8", "P2", "d1", "dd1", "-d1", "d+1"] do
      assert Interval.new(name) == {:error, :invalid_quality}, name
    end

    assert Interval.new(:perfect, 3) == {:error, :invalid_quality}
    assert Interval.new(:major, 4) == {:error, :invalid_quality}
    assert Interval.new(:diminished, 1) == {:error, :invalid_quality}
    assert Interval.new({:diminished, 2}, -1) == {:error, :invalid_quality}
    assert Interval.new({:augmented, 0}, 3) == {:error, :invalid_quality}

    assert_raise ArgumentError,
                 "cannot build Ligeti.Pitch.Interval, reason: :invalid_quality",
                 fn ->
                   Interval.new!(:perfect, 3)
                 end
  end

  @tag obligation: "ligeti.pitch.I12"
  test "wrong argument types fail a guard" do
    assert_raise FunctionClauseError, fn -> Interval.new(3) end
    assert_raise FunctionClauseError, fn -> Interval.new(:major, "3") end
    assert_raise FunctionClauseError, fn -> Interval.new(:major, 3.0) end
    assert_raise FunctionClauseError, fn -> Interval.new("major", 3) end
  end

  @tag obligation: "ligeti.pitch.I13"
  property "number is the staff steps counted from 1, signed by direction" do
    check all i <- interval() do
      steps = Interval.steps(i)
      semitones = Interval.semitones(i)

      expected =
        cond do
          steps > 0 -> steps + 1
          steps < 0 -> steps - 1
          semitones < 0 -> -1
          true -> 1
        end

      assert Interval.number(i) == expected
    end
  end

  @tag obligation: "ligeti.pitch.I13"
  property "a twelve-tone interval is rebuilt from its quality and number" do
    check all i <- twelve_tone_interval() do
      refute Interval.quarter_tone?(i)
      assert is_integer(Interval.semitones(i))
      assert Interval.new!(Interval.quality(i), Interval.number(i)) == i
    end
  end

  @tag obligation: "ligeti.pitch.I13"
  property "a quarter-tone interval is its quality and number plus half a semitone" do
    check all i <- interval() do
      quality = Interval.quality(i)
      number = Interval.number(i)
      twelve_tone = Interval.new!(quality, number)
      half_step_up_or_down = if number > 0, do: 0.5, else: -0.5

      refute is_nil(quality)

      if Interval.quarter_tone?(i) do
        assert is_float(Interval.semitones(i))
        assert Interval.semitones(i) == Interval.semitones(twelve_tone) + half_step_up_or_down
      else
        assert is_integer(Interval.semitones(i))
        assert twelve_tone == i
      end
    end
  end

  @tag obligation: "ligeti.pitch.I13"
  test "reader examples" do
    neutral_third_down = Interval.new!("-m+3")

    assert Interval.quality(neutral_third_down) == :minor
    assert Interval.quarter_tone?(neutral_third_down)
    assert Interval.number(neutral_third_down) == -3
    assert Interval.semitones(neutral_third_down) === -3.5

    assert Interval.quality(Interval.new!("+AA4")) == {:augmented, 2}
    assert Interval.quality(Interval.new!("+d5")) == {:diminished, 1}
    assert Interval.quality(Interval.new!("-A1")) == {:augmented, 1}
    assert Interval.number(Interval.new!("-A1")) == -1
    assert Interval.quality(Interval.new!("P1")) == :perfect
  end

  @tag obligation: "ligeti.pitch.I14"
  property "add sums steps and semitones" do
    check all i <- interval(), j <- interval() do
      sum = Interval.add(i, j)

      assert Interval.steps(sum) == Interval.steps(i) + Interval.steps(j)
      assert Interval.semitones(sum) == Interval.semitones(i) + Interval.semitones(j)
      assert Interval.add(j, i) == sum
    end
  end

  @tag obligation: "ligeti.pitch.I14"
  property "negate reverses an interval, and the unison is the identity" do
    check all i <- interval() do
      unison = Interval.new!("P1")
      negated = Interval.negate(i)

      assert Interval.steps(negated) == -Interval.steps(i)
      assert Interval.semitones(negated) == -Interval.semitones(i)
      assert Interval.negate(negated) == i
      assert Interval.add(i, negated) == unison
      assert Interval.add(i, unison) == i
    end
  end

  @tag obligation: "ligeti.pitch.I14"
  test "add examples" do
    assert Interval.add(Interval.new!("M3"), Interval.new!("m3")) == Interval.new!("P5")
    assert Interval.add(Interval.new!("P5"), Interval.new!("P4")) == Interval.new!("P8")
    assert Interval.add(Interval.new!("M3"), Interval.new!("M3")) == Interval.new!("A5")
    assert Interval.add(Interval.new!("m+3"), Interval.new!("m+3")) == Interval.new!("P5")
    assert Interval.add(Interval.new!("M3"), Interval.new!("-m3")) == Interval.new!("A1")
  end

  @tag obligation: "ligeti.pitch.I15"
  property "between measures staff steps and semitones" do
    check all a <- pitch(), b <- pitch() do
      i = Interval.between(a, b)
      staff_a = 7 * a.octave + @staff_index[a.step]
      staff_b = 7 * b.octave + @staff_index[b.step]

      assert Interval.steps(i) == staff_b - staff_a
      assert Interval.semitones(i) == Pitch.number(b) - Pitch.number(a)
      assert Interval.between(b, a) == Interval.negate(i)
      assert Interval.between(a, a) == Interval.new!("P1")
    end
  end

  @tag obligation: "ligeti.pitch.I15"
  test "between examples" do
    c4 = Pitch.new!(:c, 4)

    assert Interval.between(c4, Pitch.new!(:e, 4)) == Interval.new!("M3")
    assert Interval.between(Pitch.new!(:e, 4), c4) == Interval.new!("-M3")
    assert Interval.between(c4, Pitch.new!(:c, :flat, 4)) == Interval.new!("-A1")
    assert Interval.between(c4, Pitch.new!(:c, :quarter_sharp, 4)) == Interval.new!("P+1")
    assert Interval.between(Pitch.new!(:b, :sharp, 3), c4) == Interval.new!("d2")
    assert Interval.between(c4, Pitch.new!(:e, 5)) == Interval.new!("M10")
  end
end
