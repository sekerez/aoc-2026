Code.require_file("../../scripts/real/day_04.exs", __DIR__)

defmodule Day04Test do
  use ExUnit.Case, async: true

  @simple_barcode "rgbrgbrgbr"
  @first_wildcard "?rg"
  @one_instr "??b?????"
  @four_instr "??bg?v??"
  @five_instr "o??v???y"

  for {name, barcode, p1, p2} <- [
        {"simple barcode", @simple_barcode, 3, 3},
        {"first wildcard", @first_wildcard, 2, 2},
        {"one instruction", @one_instr, 1, 1},
        {"four instructions", @four_instr, 4, 4},
        {"five instructions", @five_instr, 5, 5},
        {"all wildcards", "???", 1, 1},
        {
          "full testcases",
          Enum.join(
            [
              @simple_barcode,
              @first_wildcard,
              @one_instr,
              @four_instr,
              @five_instr,
              "???",
              "r?b",
              "bb?o?r?"
            ],
            "\n"
          ),
          25,
          6
        }
      ] do
    describe name do
      setup do
        %{input: Day04.parse_input(unquote(barcode))}
      end

      test "part 1", %{input: input} do
        assert Day04.part_1(input) == unquote(p1)
      end

      test "part 2", %{input: input} do
        assert Day04.part_2(input) == unquote(p2)
      end
    end
  end
end
