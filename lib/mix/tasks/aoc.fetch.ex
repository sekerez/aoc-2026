defmodule Mix.Tasks.Aoc.Fetch do
  @shortdoc "Download your puzzle input: mix aoc.fetch DAY | FIRST-LAST [--year Y]"
  @moduledoc """
  Downloads inputs/dayNN.txt (or inputs/YEAR_dayNN.txt for
  past years) using your session cookie, taken from the
  AOC_SESSION env var or from ~/.config/aoc/session.

      mix aoc.fetch 3
      mix aoc.fetch 1-6
      mix aoc.fetch 1-12 --year 2025

  Polite by design: an existing file is never re-downloaded (inputs do not
  change), locked days are refused locally, requests are spaced out, and a
  User-Agent with contact details is sent. Edit @user_agent before use.
  """
  use Mix.Task

  # AoC asks automated tools to identify their maintainer. CHANGE THIS.
  @user_agent "github.com/YOUR_USER/aoc2026 by you@example.com (Elixir :httpc)"
  @default_year 2026
  @pause_ms 5_000

  @impl Mix.Task
  def run(argv) do
    {opts, args, _} = OptionParser.parse(argv, strict: [year: :integer])
    year = opts[:year] || @default_year

    days =
      case args do
        [spec] -> parse_days(spec)
        _ -> Mix.raise("usage: mix aoc.fetch DAY | FIRST-LAST [--year Y]")
      end

    {:ok, _} = Application.ensure_all_started(:inets)
    {:ok, _} = Application.ensure_all_started(:ssl)
    session = session!()

    days
    |> Enum.reject(&have?(year, &1))
    |> Enum.filter(&unlocked?(year, &1))
    |> Enum.with_index()
    |> Enum.each(fn {day, i} ->
      if i > 0, do: Process.sleep(@pause_ms)
      fetch!(year, day, session)
    end)
  end

  defp parse_days(spec) do
    case String.split(spec, "-") do
      [d] -> [String.to_integer(d)]
      [a, b] -> Enum.to_list(String.to_integer(a)..String.to_integer(b))
    end
  end

  # The current year goes to inputs/dayNN.txt; past years go to
  # inputs/YEAR_dayNN.txt so they never collide with this year's files.
  defp target(year, day) do
    if year == @default_year,
      do: Aoc.Input.path(day),
      else: Path.join(Aoc.Input.dir(), "#{year}_day#{Aoc.pad(day)}.txt")
  end

  defp have?(year, day) do
    path = target(year, day)
    exists = File.exists?(path) and File.stat!(path).size > 0
    if exists, do: Mix.shell().info("have   #{path}")
    exists
  end

  # Puzzles unlock at midnight US Eastern (EST, UTC-5) = 05:00 UTC.
  defp unlocked?(year, day) do
    unlock = DateTime.new!(Date.new!(year, 12, day), ~T[05:00:00], "Etc/UTC")
    ok = DateTime.compare(DateTime.utc_now(), unlock) != :lt
    unless ok, do: Mix.shell().info("locked day #{day} (unlocks #{unlock})")
    ok
  end

  defp session! do
    file = Path.expand("~/.config/aoc/session")

    cond do
      s = System.get_env("AOC_SESSION") -> String.trim(s)
      File.exists?(file) -> file |> File.read!() |> String.trim()
      true -> Mix.raise("set AOC_SESSION or write your cookie to #{file}")
    end
  end

  defp fetch!(year, day, session) do
    url = ~c"https://adventofcode.com/#{year}/day/#{day}/input"

    headers = [
      {~c"cookie", String.to_charlist("session=" <> session)},
      {~c"user-agent", String.to_charlist(@user_agent)}
    ]

    ssl = [
      verify: :verify_peer,
      cacerts: :public_key.cacerts_get(),
      customize_hostname_check: [
        match_fun: :public_key.pkix_verify_hostname_match_fun(:https)
      ]
    ]

    case :httpc.request(:get, {url, headers}, [ssl: ssl, timeout: 20_000], body_format: :binary) do
      {:ok, {{_, 200, _}, _, body}} ->
        path = target(year, day)
        File.mkdir_p!(Path.dirname(path))
        File.write!(path, body)
        Mix.shell().info("saved  #{path} (#{byte_size(body)} bytes)")

      {:ok, {{_, status, _}, _, body}} ->
        Mix.raise("day #{day}: HTTP #{status}: #{String.slice(body, 0, 120)}")

      {:error, reason} ->
        Mix.raise("day #{day}: #{inspect(reason)}")
    end
  end
end
