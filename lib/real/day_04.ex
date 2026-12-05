defmodule Day04 do
  def parse_input(raw) do
    raw
    |> String.split("\n")
    |> Enum.map(&(&1 |> String.trim() |> String.graphemes()))
    |> Enum.filter(&(not Enum.empty?(&1)))
  end

  def instr_match({left, right}), do: left == "?" or right == "?" or left == right

  def barcode_matches_snippet?([], _), do: true

  def barcode_matches_snippet?(barcode, snippet) do
    {barc_head, remaining_barcode} = Enum.split(barcode, length(snippet))

    instruction_pairs = Enum.zip(snippet, barc_head)

    matches? = instruction_pairs |> Enum.all?(&instr_match/1)

    constrained_snippet =
      instruction_pairs
      |> Enum.map(fn
        {snip_instr, "?"} -> snip_instr
        {_, barc_instr} -> barc_instr
      end)

    matches? and barcode_matches_snippet?(remaining_barcode, constrained_snippet)
  end

  def next_snippet({current, [head | remaining]}), do: {current ++ [head], remaining}

  def part_1(input) do
    input
    |> Enum.map(fn barcode ->
      snippets =
        Stream.iterate({[], barcode}, fn {left, [right_head | right_tail]} ->
          {left ++ [right_head], right_tail}
        end)
        |> Stream.drop(1)
        |> Stream.map(fn {snippet, _} -> snippet end)

      valid_snippet = Enum.find(snippets, &barcode_matches_snippet?(barcode, &1))

      length(valid_snippet)
    end)
    |> Enum.sum()
  end

  def part_2(input) do
    joined_input = List.flatten(input)

    part_1([joined_input])
  end
end
