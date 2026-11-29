# docs/analysis.md defines the helpers in this file.
# The tests create a WeighingMachine with a precision, set its weight and
# tare adjustment, and read its display weight.
module Rosetta::Languages::CSharp::Analysis
  class WeighingMachine < Common
    guard_auto_properties! "Precision", "TareAdjustment"
    guard_getter_only! "Precision"
    guard_private_fields!
    guard_general_idioms!
  end
end
