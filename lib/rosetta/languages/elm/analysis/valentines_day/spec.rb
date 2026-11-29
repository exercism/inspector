# docs/analysis.md defines the helpers in this file.
# The exercise teaches custom types and `case`.
module Rosetta::Languages::Elm::Analysis
  class ValentinesDay < Common
    guard_requires! :case_of_expr, in: "rateActivity", comment: "elm.valentines-day.use_case_statement", type: :essential
  end
end
