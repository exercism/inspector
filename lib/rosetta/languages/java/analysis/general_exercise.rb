# The analysis of any exercise without its own folder in `analysis/`.
module Rosetta::Languages::Java::Analysis
  class GeneralExercise < Common
    guard_main_method!
    guard_print_statements!
    guard_todo_comments!
  end
end
