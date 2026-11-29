defmodule Aoc.Day00Test do
  use ExUnit.Case, async: true
  import Aoc.Day00

  @sample """
  3 8 1
  10 -2
  4 4 7 6
  """

  test "part 1 on the sample" do
    assert part1(@sample) == 41
  end

  test "part 2 on the sample" do
    assert part2(@sample) == 25
  end
end
