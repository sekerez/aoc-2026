defmodule Day01 do
  def part_1(lst) do
    lst
    |> Enum.frequencies()
    |> Map.to_list()
    |> Enum.sort(&(elem(&1, 1) > elem(&2, 1)))
    |> Enum.take(3)
    |> Enum.reduce(1, &(elem(&1, 0) * &2))
    |> dbg
  end

  def part_2(lst) do
    lst
    |> Enum.frequencies()
    |> Map.to_list()
    |> Enum.sort(&(elem(&1, 1) < elem(&2, 1)))
    |> Enum.take(3)
    |> Enum.reduce(1, &(elem(&1, 0) * &2))
    |> dbg
  end
end

case System.argv() do
  [] ->
    input =
      "inputs/day_01.txt"
      |> File.read!()
      |> String.split()
      |> Enum.map(&String.to_integer/1)

    ans = Day01.part_1(input)
    IO.puts("The answer for part 1 is #{ans}")

    ans = Day01.part_2(input)
    IO.puts("The answer for part 2 is #{ans}")
end
