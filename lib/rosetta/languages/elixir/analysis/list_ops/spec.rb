# docs/analysis.md defines the helpers in this file.
# The exercise asks for each list function to be written by hand.
module Rosetta::Languages::Elixir::Analysis
  class ListOps < Common
    guard_avoids!(*LIST_WALKS, "{{_}} ++ {{_}}", "{{_}} -- {{_}}", "hd({{...}})", "tl({{...}})", "{{_}} in {{_}}",
                  "length({{...}})", "Kernel.length", comment: "elixir.list-ops.do_not_use_list_functions", type: :essential)
    guard_common_checks!
  end
end
