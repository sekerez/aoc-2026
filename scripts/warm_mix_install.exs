# Run ONLINE, once per Elixir/OTP install:  elixir scripts/warm_mix_install.exs
# Mix.install caches by a hash of (this exact dep list + config + Elixir/OTP version),
# so copy this exact list into the top of any standalone .exs you want to run offline.
Mix.install([
  {:libgraph, "~> 0.17"},
  {:nimble_parsec, "~> 1.4"},
  {:memoize, "~> 1.4"},
  {:heap, "~> 3.0"},
  {:jason, "~> 1.4"},
  {:benchee, "~> 1.5"}
])

IO.puts("Mix.install cache: " <> Path.join(Mix.Utils.mix_cache(), "installs"))
IO.inspect(Graph.new() |> Graph.add_edge(:a, :b) |> Graph.edges(), label: "libgraph works")
