# defmodule InstructionParser do
#   import NimbleParsec
#   range = integer(min: 1) |> ignore(string("-")) |> integer(min: 1) |> tag(:range)
#   nums = repeat(ignore(string(",")) |> integer(min: 1)) |> tag(:nums)
#
#   defparsec(
#     :input,
#     repeat(range |> concat(nums) |> optional(ignore(string("\n"))) |> tag(:line))
#   )
# end

defmodule Day06 do
  @moduledoc """
  Visibility from the storms is so bad that you don't even notice the towering control tower until you're almost right next to it. Although there haven't been any planes in or out recently, an entire delivery of pixie dust is still here from one of the last planes that made it in. Since it's not a very safe substance to handle, the Elves shoo you away while they transfer it to the train.

  Because no planes are flying, the airfield staff are taking this opportunity to install a completely new airfield lighting system. The lighting system is a large, square grid of lights; each light is connected to the orthogonally (not diagonally) adjacent lights by wires.

  There's just one problem: the lighting system is currently all tangled up, and the Elves are having trouble untangling it. Fortunately, it comes with an instruction manual (your puzzle input) which describes which lights are connected to which other lights.

  For example, suppose you had the following instruction manual:

  7-8
  6-9,8
  1-4,6
  5-7,6,2
  9-2,4
  3-1
  8-3
  Each line of text contains the ID of a light, a dash, and then a comma-separated list of other light IDs that the first light is connected to. So, the line 7-8 means "light 7 is connected to light 8", while the line 5-7,6,2 means "light 5 is connected to light 7, light 6, and light 2" (but says nothing about whether lights 7, 6, or 2 are connected with each other). Connections aren't directional; 1-2 means the same thing as 2-1.

  Visually, the above example unfolds into the following shape:

  4--9--2
  |  |  |
  1--6--5
  |  |  |
  3--8--7
  To begin, the Elves would like to know the ID of the light which is exactly in the middle of the grid. In the above example, the ID of the light in the middle of the grid is 6.

  Analyze the wire connections described in the instruction manual. What is the ID of the light which is exactly in the middle of the grid?
  """

  def parse_input(raw) do
    raw
    |> String.split("\n", trim: true)
    |> Enum.flat_map(fn line ->
      [light, conns] = String.split(line, "-")
      light = String.to_integer(light)

      for c <- String.split(conns, ","), do: {light, String.to_integer(c)}
    end)
    |> Enum.reduce(%{}, fn {a, b}, acc ->
      acc
      |> Map.update(a, MapSet.new([b]), &MapSet.put(&1, b))
      |> Map.update(b, MapSet.new([a]), &MapSet.put(&1, a))
    end)
  end

  def distance(edge, connections, q, seen) do
    case :queue.out(q) do
      {:empty, _} ->
        raise "there has to be a connection"

      {{:value, {^edge, dist}}, _q} ->
        dist

      {{:value, {current, dist}}, q} ->
        next = for neighbor <- connections[current], neighbor not in seen, do: neighbor
        q = Enum.reduce(next, q, fn n, q -> :queue.in({n, dist + 1}, q) end)
        distance(edge, connections, q, Enum.into(next, seen))
    end
  end

  def is_center(origin, connections, edges) do
    # returns {nil, q, next} if not, {light, q, next} if yes
    seen = MapSet.new([origin])
    q = :queue.from_list([{origin, 0}])

    distances =
      edges
      |> Enum.map(&distance(&1, connections, q, seen))
      |> Enum.uniq()

    if length(distances) == 1, do: origin, else: nil
  end

  def part_1(input) do
    edges =
      input
      |> Enum.filter(fn {_, conns} -> MapSet.size(conns) == 2 end)
      |> Enum.map(fn {light, _} -> light end)

    input
    |> Enum.filter(fn {_, conns} -> MapSet.size(conns) == 4 end)
    |> Enum.map(fn {light, _} -> light end)
    |> Stream.map(&is_center(&1, input, edges))
    |> Enum.find(&(&1 != nil))
  end

  def part_2(input) do
    seen = MapSet.new()
    # search_2(input, seen, 0) |> Enum.sum()
  end
end
