defmodule Aoc.Input do
  @moduledoc "Reading and parsing helpers shared by every day."

  @doc "Default input path for a day, relative to the project root."
  def path(day), do: Path.join(dir(), "day#{Aoc.pad(day)}.txt")

  @doc "Input directory; override with AOC_INPUTS=/some/dir."
  def dir, do: System.get_env("AOC_INPUTS", "inputs")

  @doc "Read a file, normalise Windows line endings, drop the trailing newline."
  def read!(path) do
    path
    |> File.read!()
    |> String.replace("\r\n", "\n")
    |> String.trim_trailing()
  end

  @doc "Non-empty lines."
  def lines(text), do: String.split(text, "\n", trim: true)

  @doc "Blocks separated by blank lines, each block as a list of lines."
  def paragraphs(text) do
    text |> String.split(~r/\n\s*\n/, trim: true) |> Enum.map(&lines/1)
  end

  @doc "Every integer in a string, including negatives: \"a-3 b12\" -> [-3, 12]."
  def ints(text) do
    ~r/-?\d+/ |> Regex.scan(text) |> Enum.map(fn [s] -> String.to_integer(s) end)
  end

  @doc "Grid as %{{row, col} => char}, plus the dimensions {rows, cols}."
  def grid(text) do
    rows = lines(text)

    map =
      for {line, r} <- Enum.with_index(rows),
          {ch, c} <- line |> String.graphemes() |> Enum.with_index(),
          into: %{},
          do: {{r, c}, ch}

    {map, {length(rows), rows |> hd() |> String.length()}}
  end
end
