# The analysis of any exercise without its own folder in `analysis/`.
module Rosetta::Languages::Scala::Analysis
  class GeneralExercise < Common
    guard_unnecessary_return!
    guard_main_function!
    guard_console_writes!
  end
end
