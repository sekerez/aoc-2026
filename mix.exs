defmodule Aoc.MixProject do
  use Mix.Project

  def project do
    [
      app: :aoc,
      version: "0.1.0",
      elixir: "~> 1.14",
      start_permanent: Mix.env() == :prod,
      deps: deps(),
      escript: [main_module: Aoc.CLI, name: "aoc"]
    ]
  end

  def application do
    [extra_applications: [:logger, :inets, :ssl]]
  end

  defp deps do
    [
      # Graphs: BFS/Dijkstra/A*, topological sort, components
      {:libgraph, "~> 0.17"},
      # Parser combinators for gnarly input formats
      {:nimble_parsec, "~> 1.4"},
      # defmemo macro (cache backed by ETS)
      {:memoize, "~> 1.4"},
      # Min/max heap for Dijkstra-style searches
      {:heap, "~> 3.0"},
      {:jason, "~> 1.4"},
      # Dev tooling
      {:benchee, "~> 1.5", only: :dev},
      {:credo, "~> 1.7", only: [:dev, :test], runtime: false},
      {:dialyxir, "~> 1.4", only: [:dev, :test], runtime: false},
      {:ex_doc, "~> 0.40", only: :dev, runtime: false}
    ]
  end
end
