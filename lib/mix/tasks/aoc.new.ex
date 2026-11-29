defmodule Mix.Tasks.Aoc.New do
  @shortdoc "Generate lib/aoc/dayNN.ex and test/dayNN_test.exs"
  @moduledoc "mix aoc.new 3   # never overwrites existing files"
  use Mix.Task

  @impl Mix.Task
  def run([day]) do
    nn = day |> String.to_integer() |> Aoc.pad()

    create("lib/aoc/day#{nn}.ex", """
    defmodule Aoc.Day#{nn} do
      import Aoc.Input, warn: false

      def part1(_input) do
        :todo
      end

      def part2(_input) do
        :todo
      end
    end
    """)

    create("test/day#{nn}_test.exs", ~s'''
    defmodule Aoc.Day#{nn}Test do
      use ExUnit.Case, async: true
      import Aoc.Day#{nn}

      # Paste the example from the puzzle page here (no trailing newline needed).
      @sample """
      1 2 3
      """

      test "part 1 on the sample" do
        assert part1(@sample) == :todo
      end

      @tag :skip
      test "part 2 on the sample" do
        assert part2(@sample) == :todo
      end
    end
    ''')
  end

  def run(_), do: Mix.raise("usage: mix aoc.new DAY")

  defp create(path, contents) do
    if File.exists?(path) do
      Mix.shell().info("skip   #{path} (exists)")
    else
      File.mkdir_p!(Path.dirname(path))
      File.write!(path, contents)
      Mix.shell().info("create #{path}")
    end
  end
end
