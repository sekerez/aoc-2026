defmodule Aoc do
  @moduledoc """
  Entry points shared by `mix aoc.run`, the escript and IEx.

      iex> Aoc.run(1)          # both parts on inputs/day01.txt
      iex> Aoc.run(1, 2)       # part 2 only
  """

  @doc "Module for a day number: 1 -> Aoc.Day01."
  def day_module(day) when is_integer(day) do
    Module.concat(Aoc, "Day" <> pad(day))
  end

  @doc "Zero-padded day: 1 -> \"01\"."
  def pad(day), do: day |> Integer.to_string() |> String.pad_leading(2, "0")

  @doc "Run one or both parts of a day, print answers with timings."
  def run(day, parts \\ [1, 2], path \\ nil) do
    mod = day_module(day)

    unless Code.ensure_loaded?(mod) do
      raise ArgumentError, "#{inspect(mod)} not found (try: mix aoc.new #{day})"
    end

    input = Aoc.Input.read!(path || Aoc.Input.path(day))

    for part <- List.wrap(parts) do
      {usec, answer} = :timer.tc(fn -> apply(mod, :"part#{part}", [input]) end)
      IO.puts("Day #{pad(day)} part #{part}: #{inspect(answer)}  (#{format_time(usec)})")
      answer
    end
  end

  defp format_time(usec) when usec < 1_000, do: "#{usec} us"
  defp format_time(usec) when usec < 1_000_000, do: "#{Float.round(usec / 1_000, 1)} ms"
  defp format_time(usec), do: "#{Float.round(usec / 1_000_000, 2)} s"
end
