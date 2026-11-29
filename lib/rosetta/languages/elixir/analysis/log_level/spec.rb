# docs/analysis.md defines the helpers in this file.
# The exercise teaches `cond`.
module Rosetta::Languages::Elixir::Analysis
  class LogLevel < Common
    guard_requires! "cond {{...}}", in: %w[to_label alert_recipient], comment: "elixir.log-level.use_cond", type: :essential
    guard_common_checks!
  end
end
