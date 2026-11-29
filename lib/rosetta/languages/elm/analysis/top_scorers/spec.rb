# docs/analysis.md defines the helpers in this file.
# The exercise teaches the `Dict` module, so each function asks for the
# function that does its job.
module Rosetta::Languages::Elm::Analysis
  class TopScorers < Common
    guard_requires! "Dict.filter", in: "removeInsignificantPlayers", comment: "elm.top-scorers.use_filter", type: :essential
    guard_requires! "Dict.insert", in: "resetPlayerGoalCount", comment: "elm.top-scorers.use_insert", type: :essential

    # A `Dict` already keeps its keys in order.
    guard_avoids! "List.sort", in: "formatPlayers", comment: "elm.top-scorers.dont_use_sort", type: :essential
    guard_requires! "Dict.merge", in: "combineGames", comment: "elm.top-scorers.use_merge", type: :essential
    guard_requires! "updateGoalCountForPlayer",
                    in: "aggregateScorers",
                    comment: "elm.top-scorers.use_foldl_and_updateGoalCountForPlayer",
                    type: :essential
    guard_requires! "List.foldl", "List.foldr",
                    in: "aggregateScorers",
                    comment: "elm.top-scorers.use_foldl_and_updateGoalCountForPlayer",
                    type: :essential
    guard_requires! "Maybe.withDefault", in: "formatPlayer", comment: "elm.top-scorers.use_withDefault", type: :essential
  end
end
