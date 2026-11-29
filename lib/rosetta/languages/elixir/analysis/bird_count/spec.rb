# docs/analysis.md defines the helpers in this file.
# The exercise teaches recursion.
module Rosetta::Languages::Elixir::Analysis
  class BirdCount < Common
    guard_avoids!(*LIST_WALKS, comment: "elixir.bird-count.use_recursion", type: :essential)
    guard_common_checks!
  end
end
