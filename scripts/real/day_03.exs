defmodule Day03 do
  def parse_input(raw) do
    raw_rows =
      raw
      |> String.split("\n")
      |> Enum.map(&String.trim/1)
      |> Enum.filter(&(String.length(&1) != 0))

    height = length(raw_rows)
    length_ = List.first(raw_rows) |> String.length()

    row_index =
      raw_rows
      |> Enum.map(fn line ->
        line
        |> String.graphemes()
        |> Enum.with_index()
        |> Enum.filter(&(elem(&1, 0) == "#"))
        |> Enum.map(&elem(&1, 1))
      end)

    tree_map =
      for {cols, row} <- Enum.with_index(row_index),
          col <- cols,
          into: MapSet.new(),
          do: {row, col}

    {tree_map, row_index, height, length_}
  end

  def generate_row_sides([]), do: []

  def generate_row_sides([nw | remaining_cols]) do
    sides_with_nw = Enum.map(remaining_cols, &{nw, &1})
    sides_with_nw ++ generate_row_sides(remaining_cols)
  end

  def part_1(tree_map, row_index) do
    row_index
    |> Enum.with_index()
    |> Enum.map(fn {cols, row_n} ->
      possible_sides = generate_row_sides(cols)

      possible_sides
      |> Enum.filter(fn {west, east} ->
        side_length = east - west

        MapSet.member?(tree_map, {row_n + side_length, west}) &&
          MapSet.member?(tree_map, {row_n + side_length, east})
      end)
      |> Enum.count()
    end)
    |> Enum.sum()
  end

  def generate_diagonal_sides(row_index, n_col, n_row, height, length_) do
    {n_col, n_row, height, length_}

    side_can_be_square = fn w_row, w_col ->
      vertical_offset = w_row - n_row
      horizontal_offset = n_col - w_col

      n_col + vertical_offset < length_ &&
        w_row + horizontal_offset < height
    end

    row_index
    |> Enum.with_index()
    |> Enum.filter(fn {_, w_row} -> n_row <= w_row end)
    |> Enum.map(fn {cols, w_row} ->
      cols
      |> Enum.filter(&(n_col > &1 && side_can_be_square.(w_row, &1)))
      |> Enum.map(&{{n_row, n_col}, {w_row, &1}})
    end)
    |> List.flatten()
  end

  # ok here the trick is to count
  # any cols that are sw of the nw corner
  def part_2(tree_map, row_index, height, length_) do
    tree_map
    |> MapSet.to_list()
    |> Enum.map(fn {row, col} ->
      possible_sides = generate_diagonal_sides(row_index, col, row, height, length_)

      possible_sides
      |> Enum.filter(fn {{n_row, n_col}, {w_row, w_col}} ->
        vertical_offset = w_row - n_row
        horizontal_offset = n_col - w_col
        s_edge = {w_row + horizontal_offset, w_col + vertical_offset}
        e_edge = {n_row + horizontal_offset, n_col + vertical_offset}

        MapSet.member?(tree_map, s_edge) && MapSet.member?(tree_map, e_edge)
      end)
      |> Enum.count()
      |> dbg()
    end)
    |> Enum.sum()
  end
end

case System.argv() do
  [] ->
    raw = File.read!("inputs/day_03.txt")
    {tree_map, row_index, height, length_} = Day03.parse_input(raw)

    ans = Day03.part_1(tree_map, row_index)
    IO.puts("The answer for part 1 is #{ans}")

    ans_2 = Day03.part_2(tree_map, row_index, height, length_)
    IO.puts("The answer for part 2 is #{ans_2}")

  ["practice"] ->
    practice_raws = [
      # """
      # #..#..#
      # .......
      # .......
      # #..#..#
      # .......
      # .......
      # #..#..#
      # """,
      """
      #.###
      .##.#
      ##.##
      .#.#.
      .##.#
      """
      # """
      # ..#....
      # ....#..
      # .#....#
      # ...#...
      # #....#.
      # ..#....
      # ....#..
      # """
    ]

    for raw <- practice_raws do
      {tree_map, row_index, height, length_} = Day03.parse_input(raw)

      dbg({tree_map, row_index})

      ans = Day03.part_1(tree_map, row_index)
      IO.puts("The answer for part 1 is #{ans}")

      ans_2 = Day03.part_2(tree_map, row_index, height, length_)
      IO.puts("The answer for part 2 is #{ans_2}")
    end
end
