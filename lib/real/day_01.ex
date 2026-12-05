defmodule Day01 do
  def parse_input(raw) do
    raw |> String.split() |> Enum.map(&String.to_integer/1)
  end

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
