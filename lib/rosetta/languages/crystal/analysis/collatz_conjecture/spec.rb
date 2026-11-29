# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class CollatzConjecture < Common
    guard_avoids! "{{_}} % {{_}}", comment: "crystal.collatz-conjecture.modulo", type: :informative
  end
end
