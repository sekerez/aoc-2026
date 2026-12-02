defmodule Day02 do
  # ok so basically a modular arithmetic problem
  # order is roygbv

  def part_1(input) do
    input
    |> Enum.reduce(0, fn command, position ->
      offset_position = rem(position, 6)

      jump =
        if command > offset_position,
          do: command - offset_position,
          else: command + 6 - offset_position

      position + jump
    end)
  end

  def part_2(input) do
    same_command_jumps =
      input
      |> Enum.frequencies()
      |> Map.to_list()
      |> Enum.map(&((elem(&1, 1) - 1) * 6))
      |> Enum.sum()

    diff_command_jumps =
      Enum.uniq(input)
      |> Enum.sort(fn
        a, b ->
          case({a, b}) do
            {0, _} -> true
            {_, 0} -> false
            _ -> a > b
          end
      end)
      |> Enum.reduce(0, fn command, position ->
        offset_position = if position != 6, do: rem(position, 6), else: 6
        current_jump = command + 6 - offset_position
        position + current_jump
      end)

    diff_command_jumps + same_command_jumps
  end
end

case System.argv() do
  [] ->
    order_list = String.graphemes("roygbv")

    input =
      "inputs/day_02.txt"
      |> File.read!()
      |> String.trim()
      |> String.graphemes()
      |> Enum.map(fn c -> Enum.find_index(order_list, &(&1 == c)) end)

    ans = Day02.part_1(input)
    IO.puts("The answer for part 1 is #{ans}")

    ans = Day02.part_2(input)
    IO.puts("The answer for part 2 is #{ans}")
end
