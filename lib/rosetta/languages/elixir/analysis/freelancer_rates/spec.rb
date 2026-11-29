# docs/analysis.md defines the helpers in this file.
# The tests call FreelancerRates.daily_rate, apply_discount, monthly_rate and
# days_in_budget.
module Rosetta::Languages::Elixir::Analysis
  class FreelancerRates < Common
    guard_calls! "apply_discount", in: %w[monthly_rate days_in_budget],
comment: "elixir.freelancer-rates.apply_discount_function_reuse"
    guard_common_checks!
  end
end
