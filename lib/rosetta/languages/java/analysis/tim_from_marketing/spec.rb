# docs/analysis.md defines the helpers in this file.
# The tests call Badge's print with an id, a name and a department, any of
# which can be null. The exercise teaches null.
module Rosetta::Languages::Java::Analysis
  class TimFromMarketing < Common
    guard_main_method!
    guard_print_statements!
    guard_avoids! "Optional.{{_}}({{...}})", comment: "java.tim-from-marketing.use_null_literal"
    guard_string_concatenation!
  end
end
