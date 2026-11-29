# docs/analysis.md defines the helpers in this file.
# The exercise teaches `Enum.random`, `:rand.uniform` and Erlang's
# formatting functions.
module Rosetta::Languages::Elixir::Analysis
  class CaptainsLog < Common
    guard_requires! "Enum.random", in: %w[random_planet_class random_ship_registry_number],
      comment: "elixir.captains-log.use_enum_random", type: :essential
    guard_avoids! "Enum.random", in: "random_stardate", comment: "elixir.captains-log.do_not_use_enum_random", type: :essential
    guard_avoids! ":rand.uniform_real", in: "random_stardate",
      comment: "elixir.captains-log.do_not_use_rand_uniform_real", type: :essential

    # A call to `:random` gets its own comment from the common checks.
    guard_requires! ":rand.uniform", ":random.{{_}}", in: "random_stardate",
      comment: "elixir.captains-log.use_rand_uniform", type: :essential
    guard_requires! ":io_lib.{{_}}", ":erlang.{{_}}", in: "format_stardate", comment: "elixir.captains-log.use_erlang",
type: :essential
    guard_common_checks!
  end
end
