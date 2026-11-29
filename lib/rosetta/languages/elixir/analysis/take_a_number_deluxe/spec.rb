# docs/analysis.md defines the helpers in this file.
# The exercise teaches GenServer.
module Rosetta::Languages::Elixir::Analysis
  class TakeANumberDeluxe < Common
    guard_requires! "use GenServer", "use GenServer, {{_}}", comment: "elixir.take-a-number-deluxe.use_genserver"
    guard_impl! "init", "handle_call", "handle_cast", "handle_info", impl: ["@impl GenServer", "@impl true"],
      comment: "elixir.take-a-number-deluxe.annotate_impl_genserver"
    guard_common_checks!
  end
end
