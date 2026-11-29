# docs/analysis.md defines the helpers in this file.
# The exercise asks for the square root to be worked out by hand.
module Rosetta::Languages::Elixir::Analysis
  class SquareRoot < Common
    guard_avoids! ":math.sqrt", ":math.pow", "Float.pow", "{{_}} ** {{_}}",
      comment: "elixir.square-root.do_not_use_built_in_sqrt", type: :essential
    guard_common_checks!
  end
end
