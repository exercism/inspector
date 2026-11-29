# docs/analysis.md defines the helpers in this file.
# The exercise teaches recursion, so it asks for no `List` functions.
module Rosetta::Languages::Elm::Analysis
  class BirdCount < Common
    guard_avoids! "List.{{_}}", comment: "elm.bird-count.do_not_use_list", type: :essential
  end
end
