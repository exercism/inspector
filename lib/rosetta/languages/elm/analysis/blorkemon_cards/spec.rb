# docs/analysis.md defines the helpers in this file.
# The exercise teaches comparison, so each function asks for the function
# or the `case` that fits it.
module Rosetta::Languages::Elm::Analysis
  class BlorkemonCards < Common
    guard_requires! "max", in: "maxPower", comment: "elm.blorkemon-cards.use_max", type: :essential
    guard_requires! "List.sortBy", in: "sortByMonsterName", comment: "elm.blorkemon-cards.use_sort_by", type: :essential
    guard_requires! "compareShinyPower", in: "expectedWinner", comment: "elm.blorkemon-cards.use_shiny_power", type: :essential
    guard_requires! :case_of_expr, in: "expectedWinner", comment: "elm.blorkemon-cards.use_case", type: :essential
  end
end
