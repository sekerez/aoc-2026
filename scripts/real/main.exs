# Usage: mix run scripts/real/main.exs <day> [input_path]
#
# Runs the DayNN module (compiled from lib/real/day_NN.ex) against
# inputs/day_NN.txt (or input_path).
#
# Expected module interface:
#   parse_input(raw :: String.t()) :: input
#   part_1(input), part_2(input)

defmodule Main do
  def run(day, input_path \\ nil) do
    nn = day |> String.to_integer() |> Integer.to_string() |> String.pad_leading(2, "0")
    module = Module.concat(["Day#{nn}"])
    input_path = input_path || "inputs/day_#{nn}.txt"

    unless Code.ensure_loaded?(module) do
      raise "#{inspect(module)} not found (expected in lib/real/day_#{nn}.ex)"
    end

    raw = File.read!(input_path)
    input = module.parse_input(raw)

    for part <- [1, 2] do
      ans = apply(module, :"part_#{part}", [input])
      IO.puts("The answer for part #{part} is #{inspect(ans)}")
    end
  end
end

case System.argv() do
  [day] -> Main.run(day)
  [day, input_path] -> Main.run(day, input_path)
  _ -> IO.puts(:stderr, "Usage: mix run scripts/real/main.exs <day> [input_path]")
end
