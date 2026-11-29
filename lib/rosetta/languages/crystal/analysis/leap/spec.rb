# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class Leap < Common
    guard_avoids_conditionals! comment: "crystal.leap.do_not_use_if_statement"
    guard_avoids! "{{_}} % {{_}}", comment: "crystal.leap.use-is-divisable_by", type: :informative
  end
end
