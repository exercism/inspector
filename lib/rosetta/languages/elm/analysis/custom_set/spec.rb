# docs/analysis.md defines the helpers in this file.
# The exercise is to build a set, so it asks for no `Set` functions.
module Rosetta::Languages::Elm::Analysis
  class CustomSet < Common
    guard_avoids! "Set.{{_}}", comment: "elm.custom-set.do_not_use_set", type: :essential
  end
end
