# docs/analysis.md defines the helpers in this file.
# The exercise asks for `keep` and `discard` to be written with recursion.
module Rosetta::Languages::Elixir::Analysis
  class Strain < Common
    guard_avoids! "Enum.filter", "Enum.reject", "Stream.filter", "Stream.reject", "for {{...}}",
      comment: "elixir.strain.use_recursion", type: :essential
    guard_common_checks!
  end
end
