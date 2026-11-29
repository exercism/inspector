# docs/analysis.md defines the helpers in this file.
# The tests run the script with a string and compare its output with the
# string reversed.
module Rosetta::Languages::Bash::Analysis
  class ReverseString < Common
    guard_leftover_boilerplate!

    # The exercise asks the student to write their own `rev`.
    guard_avoids_commands! "rev", comment: "bash.reverse-string.uses_rev"
  end
end
