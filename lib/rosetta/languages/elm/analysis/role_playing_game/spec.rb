# docs/analysis.md defines the helpers in this file.
# The exercise teaches `Maybe`.
module Rosetta::Languages::Elm::Analysis
  class RolePlayingGame < Common
    guard_requires! "Maybe.withDefault", in: "introduce", comment: "elm.role-playing-game.use_withDefault"
  end
end
