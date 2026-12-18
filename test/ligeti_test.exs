defmodule LigetiTest do
  use ExUnit.Case
  doctest Ligeti

  test "greets the world" do
    assert Ligeti.hello() == :world
  end
end
