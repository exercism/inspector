# docs/analysis.md defines the helpers in this file.
# The tests call Leap's isLeapYear with a year.
module Rosetta::Languages::Java::Analysis
  class Leap < Common
    TEST_YEARS = %w[1960 1996 2000 2400].freeze

    # The exercise is about writing the rule, so the solution mustn't ask
    # the standard library.
    BUILT_IN = /\Ajava\.(time|util\.GregorianCalendar)\b/

    guard_main_method!
    guard_print_statements!
    guard_avoids_if! comment: "java.leap.avoid_if_statements"
    guard_avoids! "{{_}} ? {{_}} ? {{_}} : {{_}} : {{_}}", "{{_}} ? {{_}} : {{_}} ? {{_}} : {{_}}",
      comment: "java.leap.avoid_multiple_ternary"

    def call
      check_for_built_ins!
      check_for_hard_coded_years!
      check_number_of_checks!
    end

    private
    ### Checks ###

    def check_for_built_ins!
      essential!("java.leap.no_built_in_methods") if uses_built_ins?
    end

    # A solution that lists the years from the tests passes them without
    # the rule.
    def check_for_hard_coded_years!
      essential!("java.general.avoid_hard_coded_test_cases") if TEST_YEARS.all? { |year| numbers.include?(year) }
    end

    # The rule needs three checks, joined by two operators:
    #   year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
    def check_number_of_checks!
      leap_method = function_named("isLeapYear")
      actionable!("java.leap.use_minimum_number_of_checks") if leap_method && boolean_operators(leap_method) > 2
    end

    ### Questions ###

    # An import or a fully qualified name, such as `java.time.Year`.
    def uses_built_ins?
      names = nodes_of_type(tree, "scoped_identifier", "scoped_type_identifier", "field_access")
      names.any? { |name| text_of(name).match?(BUILT_IN) }
    end

    def numbers = nodes_of_type(tree, "decimal_integer_literal").map(&:text)

    def boolean_operators(method)
      nodes_of_type(method, "binary_expression").count { |operation| %w[&& ||].include?(operation[:operator]&.text) }
    end
  end
end
