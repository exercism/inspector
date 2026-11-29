# docs/analysis.md defines the helpers in this file.
# The exercise asks for `accumulate` to be written with recursion.
module Rosetta::Languages::Elixir::Analysis
  class Accumulate < Common
    guard_avoids!(*LIST_WALKS, comment: "elixir.accumulate.use_recursion", type: :essential)
    guard_common_checks!
  end
end
