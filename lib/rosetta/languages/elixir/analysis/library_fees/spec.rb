# docs/analysis.md defines the helpers in this file.
# The exercise builds `calculate_late_fee` from the four functions before it.
module Rosetta::Languages::Elixir::Analysis
  class LibraryFees < Common
    guard_calls! "datetime_from_string", "return_date", "days_late", "monday?", in: "calculate_late_fee",
      comment: "elixir.library-fees.function_reuse", type: :essential
    guard_common_checks!
  end
end
