defmodule Aoc.Day00 do
  @moduledoc "Milestone 0: each line holds integers; sum them all, then sum each line's maximum."

  import Aoc.Input

  def part1(input) do
    input |> ints() |> Enum.sum()
  end

  def part2(input) do
    input
    |> lines()
    |> Enum.map(fn line -> line |> ints() |> Enum.max() end)
    |> Enum.sum()
  end
end
