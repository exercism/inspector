# docs/analysis.md defines the helpers in this file.
# The exercise teaches maps and module attributes, with a module attribute
# for the initial score.
module Rosetta::Languages::Elixir::Analysis
  class HighScore < Common
    guard_requires! '{{_}} \\\\ @{{_}}', in: "add_player", comment: "elixir.high-score.use_default_argument_with_module_attribute"
    guard_requires! "Map.update", in: "update_score", comment: "elixir.high-score.use_map_update"
    guard_requires! "@{{_}} 0", comment: "elixir.high-score.use_module_attribute", type: :essential
    guard_requires! "@{{_}}", "add_player({{...}})", in: "reset_score", comment: "elixir.high-score.use_module_attribute",
type: :essential
    guard_common_checks!
  end
end
