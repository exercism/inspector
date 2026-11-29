# docs/analysis.md defines the helpers in this file.
# The exercise teaches errors and `rescue`, so it leaves out the comment on
# `rescue`.
module Rosetta::Languages::Elixir::Analysis
  class RpnCalculator < Common
    guard_common_checks! except: %i[no_rescue]
  end
end
