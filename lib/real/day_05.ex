defmodule ButtonParser do
  import NimbleParsec
  sep = ignore(optional(string(" ")))
  value = integer(min: 1)

  button_values =
    choice([
      string("oct") |> tag(:oct),
      string("bksp") |> tag(:bksp),
      ignore(string("*")) |> concat(value) |> unwrap_and_tag(:mult),
      ignore(string("/")) |> concat(value) |> unwrap_and_tag(:div),
      value |> ignore(string("->")) |> concat(value) |> tag(:repl),
      value |> unwrap_and_tag(:val)
    ])

  button =
    ignore(string("["))
    |> concat(button_values)
    |> ignore(string("]"))

  defparsec(
    :buttons,
    sep
    |> repeat(sep |> concat(button))
    |> ignore(optional(string("\n")))
  )
end

defmodule Day05 do
  @moduledoc """
  Fancy microwaves are similar to normal microwaves. They have a screen which can display digits, and they have buttons that let you input the cook time. However, one important difference is that fancy microwaves have unusual buttons (for optimized product experience ergonomics, apparently).

  The screen initially displays the value 0. The available buttons (your puzzle input) might be any of the following, where A and B are placeholders for numbers:

  [A]: When pressed, appends A to the displayed value. (If the displayed value was 0, it is replaced with A instead.) So, if the screen currently shows 0, pushing [3] once would change the value to 3, and pushing it a second time would change the value to 33.
  [*A]: When pressed, multiplies the displayed value by A. If the screen currently shows 0, pushing [*11] once would leave the value as 0; if the screen currently shows 123, pushing [*11] would change the value to 1353.
  [/A]: When pressed, divides the displayed value by A, rounded down. If the screen currently shows 118, pushing [/7] would change the value to 16; pushing [/7] again would change the value to 2.
  [A->B]: When pressed, replaces all instances of A in the displayed value with B. If the screen currently shows 101, pushing [1->8] would change the value to 808. If the screen currently shows 0, pushing [0->8] would change the value to 8.
  [oct]: When pressed, replaces the displayed value with the digits of its octal representation. If the screen currently shows 123, pushing [oct] would change the value to 173; pushing [oct] a second time would change the value to 255.
  [bksp]: When pressed, removes the rightmost digit of the displayed value. (If the displayed value only had one digit, the value becomes 0 instead.) If the screen currently shows 26, pushing [bksp] would change the value to 2; pushing [bksp] a second time would change the value to 0, and pushing [bksp] again would leave the value as 0.
  Rather than call you every time they want to cook something in the microwave, the Elves would like to know every number that they can reach with at most three button presses (starting from the screen displaying 0).

  For example, suppose the fancy microwave had these buttons:

  [9] [*9] [/2] [1->9] [oct] [bksp]
  Starting from 0, you could obtain the following numbers with at most three button presses (where each number is followed by an example method to obtain it):

  0: (no buttons pushed)
  1: [9][oct][bksp]
  2: [9][/2][/2]
  4: [9][/2]
  5: [9][oct][/2]
  8: [9][*9][bksp]
  9: [9]
  11: [9][oct]
  13: [9][oct][oct]
  36: [9][/2][*9]
  40: [9][*9][/2]
  49: [9][9][/2]
  81: [9][*9]
  89: [9][*9][1->9]
  99: [9][9]
  119: [9][oct][9]
  121: [9][*9][oct]
  143: [9][9][oct]
  729: [9][*9][*9]
  819: [9][*9][9]
  891: [9][9][*9]
  999: [9][9][9]
  The sum of all of these numbers (counting each distinct number only once) is 4268.

  Considering just the buttons on the Elves' fancy microwave, what is the sum of every number reachable in at most three button presses?
  """

  def parse_input(raw) do
    raw |> ButtonParser.buttons() |> elem(1)
  end

  def apply_button(button, num) do
    case {button, num} do
      {{:val, add}, _} ->
        (Integer.to_string(num) <> Integer.to_string(add))
        |> String.to_integer()

      {{:repl, [a, b]}, _} ->
        {a_str, b_str} = {Integer.to_string(a), Integer.to_string(b)}

        num
        |> Integer.to_string()
        |> String.replace(a_str, b_str)
        |> String.to_integer()

      # |> dbg()

      {_, 0} ->
        nil

      {{:oct, _}, _} ->
        num |> Integer.to_string(8) |> String.to_integer()

      {{:bksp, _}, _} ->
        div(num, 10)

      {{:mult, mult}, _} ->
        num * mult

      {{:div, dv}, _} ->
        div(num, dv)
    end
  end

  def search(_, count, stop, num) when count == stop, do: [num]

  def search(buttons, count, stop, num) do
    results = buttons |> Enum.map(&apply_button(&1, num)) |> Enum.filter(&(&1 != nil))

    results |> Stream.flat_map(fn result -> search(buttons, count + 1, stop, result) end)
  end

  def search_2(buttons, seen, num) do
    results =
      buttons
      |> Enum.map(fn button ->
        res = apply_button(button, num)
        if res >= 10_000 or res in seen, do: nil, else: res
      end)
      |> Enum.filter(&(&1 != nil))

    updated_seen = results |> Enum.into(seen)
    results |> Enum.reduce(updated_seen, fn res, acc_seen -> search_2(buttons, acc_seen, res) end)
  end

  def part_1(input) do
    search(input, 0, 3, 0) |> Enum.uniq() |> Enum.sum()
  end

  def part_2(input) do
    seen = MapSet.new()
    search_2(input, seen, 0) |> Enum.sum()
  end
end
