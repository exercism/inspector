# docs/analysis.md defines the helpers in this file.
# The exercise teaches links, with a process that starts linked.
module Rosetta::Languages::Elixir::Analysis
  class RpnCalculatorInspection < Common
    guard_avoids! "Process.link", comment: "elixir.rpn-calculator-inspection.use_start_link", type: :essential
    guard_requires! "Task.start_link", "spawn_link({{...}})", comment: "elixir.rpn-calculator-inspection.use_start_link",
type: :essential
    guard_common_checks!
  end
end
