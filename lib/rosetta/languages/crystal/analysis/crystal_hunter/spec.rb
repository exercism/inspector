# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class CrystalHunter < Common
    guard_avoids! "{{_}} == true", "{{_}} == false", "true == {{_}}", "false == {{_}}",
                  "{{_}} != true", "{{_}} != false", "true != {{_}}", "false != {{_}}",
                  comment: "crystal.crystal-hunter.true_false"
  end
end
