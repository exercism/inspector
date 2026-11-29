# docs/analysis.md defines the helpers in this file.
# The exercise teaches the `Set` module, so each function asks for the
# function that does its job.
module Rosetta::Languages::Elm::Analysis
  class GottaSnatchEmAll < Common
    guard_requires! "Set.singleton", in: "newCollection", comment: "elm.gotta-snatch-em-all.use_singleton"
    guard_requires! "Set.{{_}}", in: "removeDuplicates", comment: "elm.gotta-snatch-em-all.use_set", type: :essential
    guard_requires! "Set.diff", in: "extraCards", comment: "elm.gotta-snatch-em-all.use_diff", type: :essential
    guard_requires! "Set.intersect", in: "boringCards", comment: "elm.gotta-snatch-em-all.use_intersect", type: :essential
    guard_requires! "List.foldl", "List.foldr", in: "boringCards", comment: "elm.gotta-snatch-em-all.boringCards_use_fold"
    guard_requires! "Set.union", in: "totalCards", comment: "elm.gotta-snatch-em-all.use_union", type: :essential
    guard_requires! "List.foldl", "List.foldr", in: "totalCards", comment: "elm.gotta-snatch-em-all.totalCards_use_fold"
    guard_requires! "Set.partition", in: "splitShinyCards", comment: "elm.gotta-snatch-em-all.use_partition", type: :essential
  end
end
