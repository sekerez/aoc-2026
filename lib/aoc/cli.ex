defmodule Aoc.CLI do
  @moduledoc "escript entry point: ./aoc DAY [PART] [--input PATH]"

  def main(argv) do
    {opts, args, _} = OptionParser.parse(argv, strict: [input: :string])

    case args do
      [day] ->
        Aoc.run(String.to_integer(day), [1, 2], opts[:input])

      [day, part] ->
        Aoc.run(String.to_integer(day), [String.to_integer(part)], opts[:input])

      _ ->
        IO.puts(:stderr, "usage: aoc DAY [PART] [--input PATH]")
        System.halt(1)
    end
  end
end
