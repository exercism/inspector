# docs/analysis.md defines the helpers in this file.
# The exercise teaches processes, written by hand with `spawn`, `send` and
# `receive`.
module Rosetta::Languages::Elixir::Analysis
  class TakeANumber < Common
    guard_avoids! "use Agent", "use Agent, {{_}}", "use GenServer", "use GenServer, {{_}}", "Agent.{{_}}", "GenServer.{{_}}",
      comment: "elixir.take-a-number.do_not_use_abstractions", type: :essential
    guard_common_checks!
  end
end
