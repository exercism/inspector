# docs/analysis.md defines the helpers in this file.
# The exercise teaches `if`.
module Rosetta::Languages::Elixir::Analysis
  class NameBadge < Common
    guard_requires! "if {{...}}", comment: "elixir.name-badge.use_if", type: :essential
    guard_common_checks!
  end
end
