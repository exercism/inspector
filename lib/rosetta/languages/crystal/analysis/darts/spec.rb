# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class Darts < Common
    guard_avoids! "{{_}} ** {{_}}", "Math.sqrt({{_}})", comment: "crystal.darts.hypot"

    def call
      celebratory!("crystal.darts.uses_hypot") if contains?(tree, "Math.hypot({{_}}, {{_}})")
    end
  end
end
