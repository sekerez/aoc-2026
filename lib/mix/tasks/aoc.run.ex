defmodule Mix.Tasks.Aoc.Run do
  @shortdoc "Run a day: mix aoc.run DAY [PART] [--input PATH]"
  @moduledoc """
  Compiles the project, then runs a day's solution on inputs/dayNN.txt.

      mix aoc.run 1
      mix aoc.run 1 2
      mix aoc.run 1 --input inputs/day01.sample.txt
  """
  use Mix.Task

  @impl Mix.Task
  def run(argv) do
    # Compile and start the app (and deps such as :memoize) first.
    Mix.Task.run("app.start")
    Aoc.CLI.main(argv)
  end
end
