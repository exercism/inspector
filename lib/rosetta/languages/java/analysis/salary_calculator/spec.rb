# docs/analysis.md defines the helpers in this file.
# The tests call SalaryCalculator's salaryMultiplier, bonusMultiplier,
# bonusForProductsSold and finalSalary.
module Rosetta::Languages::Java::Analysis
  class SalaryCalculator < Common
    # The exercise teaches the ternary operator, and these methods each need
    # one choice.
    TERNARY_METHODS = %w[salaryMultiplier bonusMultiplier finalSalary].freeze

    guard_main_method!
    guard_print_statements!
    guard_reuses! "bonusMultiplier", in: "bonusForProductsSold"
    guard_reuses! "salaryMultiplier", "bonusForProductsSold", in: "finalSalary"

    def call
      check_for_ternaries!
    end

    private
    ### Checks ###

    # Name the first method with no ternary.
    def check_for_ternaries!
      method = TERNARY_METHODS.filter_map { |name| function_named(name) }.find { |found| !contains?(found, "{{_}} ? {{_}} : {{_}}") }
      essential!("java.salary-calculator.use_ternary_operators", inMethod: function_name(method)) if method
    end
  end
end
