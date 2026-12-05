Code.require_file("../../scripts/real/day_03.exs", __DIR__)

defmodule Day03Test do
  use ExUnit.Case, async: true

  # 3x3 grid of trees spaced 3 apart: 5 axis-aligned squares
  # (4 of side 3, 1 of side 6) plus 1 tilted square through the edge midpoints.
  @spaced_grid """
  #..#..#
  .......
  .......
  #..#..#
  .......
  .......
  #..#..#
  """

  @small_grid """
  #.###
  .##.#
  ##.##
  .#.#.
  .##.#
  """

  # A 3x3 lattice tilted along (1, 2) / (2, -1): no axis-aligned squares,
  # and 6 tilted ones (4 small, 1 large, 1 through the edge midpoints).
  @tilted_grid """
  ..#....
  ....#..
  .#....#
  ...#...
  #....#.
  ..#....
  ....#..
  """

  for {name, grid, p1, p2} <- [
        {"spaced grid", @spaced_grid, 5, 6},
        {"small grid", @small_grid, 1, 5},
        {"tilted grid", @tilted_grid, 0, 6}
      ] do
    describe name do
      setup do
        %{input: Day03.parse_input(unquote(grid))}
      end

      test "part 1", %{input: input} do
        assert Day03.part_1(input) == unquote(p1)
      end

      test "part 2", %{input: input} do
        assert Day03.part_2(input) == unquote(p2)
      end
    end
  end
end
