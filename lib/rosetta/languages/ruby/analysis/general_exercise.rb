# The analysis of any exercise without its own folder in `analysis/`.
module Rosetta::Languages::Ruby::Analysis
  class GeneralExercise < Common
    guard_explicit_return!
    guard_leftover_scaffolding!
    guard_self_before_method_call!
  end
end
