defmodule Day08 do
  @moduledoc """
  This mountain pass is the only entrance to a large underground neutrino collector, and so the Elves made sure to put a dedicated train station here for easy neutrino transportation.

  To access the facility, you need to know a special word which acts as the password for the pass. The pass password word used to be too easy to guess, so now the Elves instead generate it anticryptographically from a seed and some parameters (your puzzle input). Once generated, you can pass the pass password word challenge by passing the pass password word to the pass facility warden.

  The seed is a small string of letters that act as the starting point for the string extension algorithm. The algorithm lets you generate a much longer string of letters from the seed. The parameters tell you which letters in the much longer string are the actual password.

  The algorithm extends the seed into a much longer string over a series of steps. Each step takes the string from the previous step as input and produces a new, longer string. (On step 1, there is no previous step, and so its input is the seed.)

  On each step N (starting with N=1), find the N letters that start from the Nth letter in the string, and copy those letters in the reverse order to the end of the string. So, step 1 would use just the first letter of the string, step 2 would use the 2 letters starting with the 2nd letter in the string, step 3 would use the 3 letters starting with the 3rd letter in the string, and so on.

  For example, suppose you had the following situation:

  Seed: abcde
  Password start: 60
  Password length: 8
  First, use the algorithm to extend the seed until it is long enough to contain the password. In this diagram, ^ points at the letters that are about to be copied, and v points at where those letters ended up (in reverse order) after that step completed:

  Step 1:
  abcde
  ^    v
  abcdea

  Step 2:
  abcdea
  ^^   vv
  abcdeacb

  Step 3:
  abcdeacb
  ^^^   vvv
  abcdeacbedc

  Step 4:
  abcdeacbedc
   ^^^^    vvvv
  abcdeacbedccaed

  Step 5:
  abcdeacbedccaed
    ^^^^^      vvvvv
  abcdeacbedccaedebcae

  Step 6:
  abcdeacbedccaedebcae
     ^^^^^^         vvvvvv
  abcdeacbedccaedebcaecdebca

  Step 7:
  abcdeacbedccaedebcaecdebca
      ^^^^^^^             vvvvvvv
  abcdeacbedccaedebcaecdebcaaccdebc

  Step 8:
  abcdeacbedccaedebcaecdebcaaccdebc
       ^^^^^^^^                  vvvvvvvv
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb

  Step 9:
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdeb
        ^^^^^^^^^                        vvvvvvvvv
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
  0    5     12    18     2526      35

  Step 10:
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccde
         ^^^^^^^^^^                               vvvvvvvvvv
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd

  Step 11:
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccd
          ^^^^^^^^^^^                                       vvvvvvvvvvv
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
  Once the string is long enough to contain the password, it can be read from the string based on the "Password start" and "Password length" parameters:

  Password starting at 60th letter, 8 letters long:
  abcdeacbedccaedebcaecdebcaaccdebcdeaccdebbedeaccdeacbedeaccdceacbedeacc
                                                           ^^^^^^^^
  So, in this example, the password is dceacbed.

  Using the seed, password start, and password length given to you by the Elves, what is the password?
  """
  def parse_input(raw) do
    [seed, start_str, len_str] =
      raw
      |> String.split("\n")
      |> Enum.take(3)
      |> Enum.map(&(&1 |> String.split(": ") |> Enum.at(1)))

    {seed, String.to_integer(start_str), String.to_integer(len_str)}
  end

  def part_1({seed, pass_start, pass_len}) do
    {unfolded_string, _} =
      Stream.iterate({seed, 1}, fn {sequence, count} ->
        snippet =
          String.slice(sequence, count - 1, count)
          |> String.reverse()

        {sequence <> snippet, count + 1}
      end)
      |> Enum.find(fn {seq, _} ->
        String.length(seq) >= pass_start + pass_len
      end)

    String.slice(unfolded_string, pass_start - 1, pass_len)
  end

  def pascal_triangle(x) when x >= 0 do
    div(x * (x - 1), 2)
  end

  def inverse_pascal_triangle(y) when y >= 0 do
    ((:math.sqrt(8 * y + 1) - 1) / 2)
    |> floor()
  end

  def derive_snippet(seed, start, len, budget) do
    dbg({seed, start, len})

    cond do
      start + len < String.length(seed) ->
        String.slice(seed, start, len) |> String.reverse()

      budget <= 0 ->
        nil

      true ->
        flr = inverse_pascal_triangle(start)
        ceil = inverse_pascal_triangle(start + len) + 1

        dbg({flr, ceil})

        flr..ceil
        |> Enum.map(fn x ->
          sub_start = pascal_triangle(x)
          sub_len = x
          derive_snippet(seed, sub_start, sub_len, budget - 1)
        end)
        |> Enum.join()
        |> String.slice(start, len)
    end
  end

  def part_2({seed, pass_start, pass_len}) do
    # have to reverse-engineer with log(n) i think
    updated_pass_start = pass_start + 100_000_000_000_000

    derive_snippet(seed, updated_pass_start, pass_len, 0)
    |> String.reverse()
  end
end
