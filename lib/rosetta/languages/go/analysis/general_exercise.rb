# The analysis of any exercise without its own folder in `analysis/`.
module Rosetta::Languages::Go::Analysis
  class GeneralExercise < Common
    guard_omitted_error_message!
    guard_errorf_without_parameter!
    guard_custom_error!
    guard_strings_compare!
    guard_trim_space!
    guard_impossible_length!
    guard_string_length_check!
    guard_variable_assignment!
    guard_extra_variable!
  end
end
