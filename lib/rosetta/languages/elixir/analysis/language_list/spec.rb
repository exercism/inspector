# docs/analysis.md defines the helpers in this file.
# The exercise teaches lists, with the list functions of Kernel.
module Rosetta::Languages::Elixir::Analysis
  class LanguageList < Common
    guard_avoids! "Enum.{{_}}", comment: "elixir.language-list.do_not_use_enum", type: :essential
    guard_common_checks!
  end
end
