# Standalone script, no project needed: elixir scripts/day00.exs [input-file]
defmodule Day00 do
  def ints(text),
    do: ~r/-?\d+/ |> Regex.scan(text) |> Enum.map(fn [s] -> String.to_integer(s) end)

  def part1(input), do: input |> ints() |> Enum.sum()

  def part2(input) do
    input
    |> String.split("\n", trim: true)
    |> Enum.map(fn line -> line |> ints() |> Enum.max() end)
    |> Enum.sum()
  end
end

sample = """
3 8 1
10 -2
4 4 7 6
"""

41 = Day00.part1(sample)
25 = Day00.part2(sample)

case System.argv() do
  [path] ->
    input = File.read!(path)
    IO.puts("part 1: #{Day00.part1(input)}")
    IO.puts("part 2: #{Day00.part2(input)}")

  [] ->
    IO.puts("sample OK; pass an input file to solve it")
end
