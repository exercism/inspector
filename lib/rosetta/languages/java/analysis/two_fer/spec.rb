# docs/analysis.md defines the helpers in this file.
# The tests call Twofer's twofer with a name, and with null.
module Rosetta::Languages::Java::Analysis
  class TwoFer < Common
    TEST_NAMES = %w[Alice Bob].freeze

    guard_main_method!
    guard_print_statements!

    def call
      check_for_hard_coded_names!
      check_for_if!
      check_for_returns!
      check_for_format!
    end

    private
    ### Checks ###

    # A solution that lists the names from the tests passes them without
    # using the name it's given.
    def check_for_hard_coded_names!
      hard_coded = all_functions.any? { |method| strings(method).count { |text| TEST_NAMES.any? { |name| text.include?(name) } } > 1 }
      essential!("java.general.avoid_hard_coded_test_cases") if hard_coded
    end

    def check_for_if!
      actionable!("java.two-fer.use_ternary_operator") if contains_type?(tree, "if_statement")
    end

    def check_for_returns!
      actionable!("java.two-fer.use_one_return") if all_functions.any? { |method| returning_statements(method) > 1 }
    end

    def check_for_format!
      informative!("java.general.prefer_string_concatenation") if contains?(tree, "String.format({{...}})", "{{_}}.formatted({{...}})")
    end

    ### Questions ###

    # An `if` with a `return` in each branch is one statement, so it gets
    # only the comment about the `if`.
    def returning_statements(method) = statements(method).count { |statement| contains_type?(statement, "return_statement") }
  end
end
