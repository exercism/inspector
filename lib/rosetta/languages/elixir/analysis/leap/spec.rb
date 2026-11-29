# docs/analysis.md defines the helpers in this file.
# The exercise asks for the rule to be written out, so Erlang's calendar
# functions would skip it.
module Rosetta::Languages::Elixir::Analysis
  class Leap < Common
    guard_avoids! ":calendar.{{_}}", comment: "elixir.leap.erlang_calendar", type: :essential
    guard_common_checks!
  end
end
