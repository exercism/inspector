# docs/analysis.md defines the helpers in this file.
# The exercise teaches keyword lists, where one key can appear many times.
module Rosetta::Languages::Elixir::Analysis
  class WineCellar < Common
    guard_requires! "Keyword.get_values", comment: "elixir.wine-cellar.use_keyword_get_values", type: :essential
    guard_common_checks!
  end
end
