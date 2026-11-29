# docs/analysis.md defines the helpers in this file.
# The exercise teaches booleans, and every value in it is a boolean, so it
# asks for `and`, `or` and `not`.
module Rosetta::Languages::Elixir::Analysis
  class PacmanRules < Common
    guard_avoids! "{{_}} && {{_}}", "{{_}} || {{_}}", "!{{_}}", comment: "elixir.pacman-rules.use_strictly_boolean_operators"
    guard_common_checks!
  end
end
