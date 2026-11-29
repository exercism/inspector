# docs/analysis.md defines the helpers in this file.
# The exercise teaches list comprehensions.
module Rosetta::Languages::Elixir::Analysis
  class BoutiqueSuggestions < Common
    guard_requires! "for {{...}}", comment: "elixir.boutique-suggestions.use_list_comprehensions", type: :essential
    guard_avoids! "Enum.{{_}}", "Stream.{{_}}", "List.{{_}}",
      comment: "elixir.boutique-suggestions.use_list_comprehensions", type: :essential
    guard_common_checks!
  end
end
