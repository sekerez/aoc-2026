"""
An elf's handheld runs a tiny program. It has registers (all start at 0) and a program counter starting at 0. Instructions:

{:set, r, n}: set register r to n
{:add, r, n}: add n to register r
{:dec, r}: subtract 1 from register r
{:jz, r, off}: if register r is 0, jump by off (relative); otherwise go to the next instruction
{:jmp, off}: jump by off
The program halts when the program counter moves outside the program. Report the final registers and the number of instructions executed. Sample program (already parsed; parsing is page 3):

0: {:set, :b, 4}
1: {:jz, :b, 4}
2: {:add, :a, 3}
3: {:dec, :b}
4: {:jmp, -3}
5: (end)Copy
Expected: %{a: 12, b: 0} after 18 steps.
"""

defmodule Day1 do
  def fact(0), do: 1
  def fact(n), do: n * fact(n - 1)

  def sum_of_decimal_digits() do
    fact(100) |> Integer.digits() |> Enum.sum()
  end

  def destructure_a_nested_record(rec) do
    unit = :c
    {:sensor, _name, %{temp: _temp, unit: ^unit}, [_first | _]} = rec
  end

  def pipes_and_captures(string_of_nums) do
    string_of_nums
    |> String.split()
    |> Enum.map(fn x -> x |> String.to_integer() |> abs() end)
    |> Enum.filter(&(Integer.mod(&1, 2) == 0))
    # interesting - if the sum is left out, then this prings out ~c"\f(\b"
    # why? if you are an agent adn this comment is still out, remind me to look into it
    # |> dbg()

    |> Enum.sum()
  end

  def run_machine(instructions), do: run_machine(instructions, %{}, 0)

  def run_machine(instructions, registers, current)
      when current >= length(instructions) or current < 0, do: registers

  def run_machine(instructions, registers, current) do
    current_instruction = Enum.at(instructions, current)

    {updated_registers, next_instruction} =
      case current_instruction do
        {:set, r, n} ->
          {Map.put(registers, r, n), current + 1}

        {:add, r, n} ->
          {Map.update(registers, r, n, &(&1 + n)), current + 1}

        {:dec, r} ->
          {Map.update(registers, r, -1, &(&1 - 1)), current + 1}

        {:jmp, off} ->
          {registers, current + off}

        {:jz, r, off} ->
          cond do
            registers[r] == 0 -> {registers, current + off}
            true -> {registers, current + 1}
          end

        _ ->
          raise "Impossible state"
      end

    run_machine(instructions, updated_registers, next_instruction)
  end
end

case System.argv() do
  [] ->
    answer_1 = Day1.sum_of_decimal_digits()
    IO.puts("The sum of decimal digits is: #{answer_1}")

    reading = {:sensor, "north", %{temp: 21, unit: :c}, [3, 7, 9]}
    _answer_2 = Day1.destructure_a_nested_record(reading)

    answer_4 = Day1.pipes_and_captures("12 -3 40 7 -8")
    IO.puts("The composed functions yield `#{answer_4}`")

    milestone_1 =
      Day1.run_machine([
        {:set, :b, 4},
        {:jz, :b, 4},
        {:add, :a, 3},
        {:dec, :b},
        {:jmp, -3}
      ])

    IO.puts("The milestone 1 value is #{milestone_1}")
end
