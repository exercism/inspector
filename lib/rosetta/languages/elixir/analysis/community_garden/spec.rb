# docs/analysis.md defines the helpers in this file.
# The exercise teaches Agents.
module Rosetta::Languages::Elixir::Analysis
  class CommunityGarden < Common
    guard_requires! "Agent.get_and_update", in: "register", comment: "elixir.community-garden.use_get_and_update", type: :essential
    guard_common_checks!
  end
end
