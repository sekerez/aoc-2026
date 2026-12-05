# Usage: elixir scripts/real/main.exs <day> [input_path]
#
# Loads the DayNN module from scripts/real/day_NN.exs and runs it against
# inputs/day_NN.txt (or input_path). Only the `defmodule` forms of the day
# script are evaluated, so its own top-level `case System.argv()` is skipped.
#
# Expected module interface:
#   parse_input(raw :: String.t()) :: input   # optional; defaults to the raw string
#   part_1(input), part_2(input)

defmodule Main do
  def run(day, input_path \\ nil) do
    nn = day |> String.to_integer() |> Integer.to_string() |> String.pad_leading(2, "0")
    module = Module.concat(["Day#{nn}"])
    script_path = Path.join(__DIR__, "day_#{nn}.exs")
    input_path = input_path || "inputs/day_#{nn}.txt"

    load_modules(script_path)

    unless Code.ensure_loaded?(module) do
      raise "#{script_path} did not define #{inspect(module)}"
    end

    raw = File.read!(input_path)
    input = module.parse_input(raw)

    for part <- [1, 2] do
      ans = apply(module, :"part_#{part}", [input])
      IO.puts("The answer for part #{part} is #{inspect(ans)}")
    end
  end

  defp load_modules(path) do
    forms =
      case path |> File.read!() |> Code.string_to_quoted!(file: path) do
        {:__block__, _, forms} -> forms
        form -> [form]
      end

    for {:defmodule, _, _} = form <- forms do
      Code.eval_quoted(form, [], file: path)
    end
  end
end

case System.argv() do
  [day] -> Main.run(day)
  [day, input_path] -> Main.run(day, input_path)
  _ -> IO.puts(:stderr, "Usage: elixir scripts/real/main.exs <day> [input_path]")
end
