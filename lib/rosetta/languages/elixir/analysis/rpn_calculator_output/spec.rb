# docs/analysis.md defines the helpers in this file.
# The exercise teaches `try` with `rescue`, `else` and `after`, so it leaves
# out the comment on `rescue`.
module Rosetta::Languages::Elixir::Analysis
  class RpnCalculatorOutput < Common
    guard_requires! "try do {{...}} rescue {{_}}; {{...}} else {{_}}; {{...}} after {{_}}; {{...}} end",
      comment: "elixir.rpn-calculator-output.try_rescue_else_after", type: :essential
    guard_common_checks! except: %i[no_rescue]
  end
end
