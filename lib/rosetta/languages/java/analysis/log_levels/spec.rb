# docs/analysis.md defines the helpers in this file.
# The tests call LogLevels' message, logLevel and reformat with a log line.
module Rosetta::Languages::Java::Analysis
  class LogLevels < Common
    guard_main_method!
    guard_print_statements!
    guard_reuses! "message", "logLevel", in: "reformat"
    guard_string_concatenation! in: "reformat"
  end
end
