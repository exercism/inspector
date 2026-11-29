# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class ReverseString < Common
    def call
      celebratory!("crystal.reverse-string.reverse") if contains?(tree, "{{_}}.reverse")
    end
  end
end
