# docs/analysis.md defines the helpers in this file.
# The exercise is to write keep and discard, so it asks for no filter
# functions.
module Rosetta::Languages::Elm::Analysis
  class Strain < Common
    guard_avoids! "List.filter", "List.filterMap", comment: "elm.strain.do_not_use_filter", type: :essential
  end
end
