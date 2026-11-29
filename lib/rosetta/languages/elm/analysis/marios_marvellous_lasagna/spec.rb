# docs/analysis.md defines the helpers in this file.
# The exercise teaches `let`.
module Rosetta::Languages::Elm::Analysis
  class MariosMarvellousLasagna < Common
    guard_requires! :let_in_expr, in: "remainingTimeInMinutes", comment: "elm.marios-marvellous-lasagna.use_let", type: :essential
  end
end
