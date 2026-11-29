# docs/analysis.md defines the helpers in this file.
# The exercise is to write the list functions, so it asks for no `List`
# functions.
module Rosetta::Languages::Elm::Analysis
  class ListOps < Common
    guard_avoids! "List.{{_}}", comment: "elm.list-ops.do_not_use_list", type: :essential
  end
end
