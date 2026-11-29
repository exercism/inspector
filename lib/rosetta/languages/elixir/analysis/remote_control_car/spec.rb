# docs/analysis.md defines the helpers in this file.
# The tests call RemoteControlCar.new with a nickname and without one.
module Rosetta::Languages::Elixir::Analysis
  class RemoteControlCar < Common
    guard_requires! '{{_}} \\\\ {{_}}', in: "new", comment: "elixir.remote-control-car.use_default_argument"
    guard_common_checks!
  end
end
