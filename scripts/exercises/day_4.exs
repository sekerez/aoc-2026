"""
# Prompt: 

A ring of lights is described by one line, where # is on and . is off. The ring wraps, so the last light's right-hand neighbour is the first light. Every step, all lights update at the same time: a light is on in the next step if and only if exactly one of its two neighbours (left and right, not itself) is currently on.

How many lights are on after 1,000,000,000 steps?

#..#....##..
The first few steps:

0: #..#....##..
1: .##.#..#####
2: .##..###...#
3: .#####.##.#.
4: ##...#.##..#
5: .##.#..#####Copy
After 1 step 8 lights are on. Expected answer after 1,000,000,000 steps: 6.

# Notes:
- wrap around reminds me of DP
- ultimately XOR'ing the neighbors
- asks after a billion steps, feel like i can brute force it?
"""

defmodule BlinkingLights do
  def next_light(state, n) do
    l = tuple_size(state)

    prev = if n == 0, do: l - 1, else: n - 1
    next = Integer.mod(n + 1, l)

    elem(state, prev) != elem(state, next)
  end

  def brute_force(state), do: brute_force(state, 1_000_000_000)
  def brute_force(state, 0), do: state

  def brute_force(state, n) do
    next_state = 0..tuple_size(state) |> Enum.map(&next_light(state, &1)) |> List.to_tuple()
    brute_force(next_state, n - 1)
  end
end

case System.argv() do
  [] ->
    lights_raw = "#..#....##.."

    brute_input =
      lights_raw
      |> String.graphemes()
      |> Enum.map(fn c ->
        cond do
          c == "#" -> true
          c == "." -> false
          true -> raise "string should only have #'s and .'s"
        end
      end)
      |> List.to_tuple()

    brute_solution = BlinkingLights.brute_force(brute_input)
    brute_answer = brute_solution |> Enum.filter(& &1) |> length()

    IO.puts("The on lights in the brute solution are #{brute_answer}")
end
