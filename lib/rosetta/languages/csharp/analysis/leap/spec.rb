# docs/analysis.md defines the helpers in this file.
# The tests call Leap.IsLeapYear with a year.
module Rosetta::Languages::CSharp::Analysis
  class Leap < Common
    # Ask for the rule to be written out, because the exercise is about
    # writing it.
    guard_avoids! "DateTime.IsLeapYear({{_}})", comment: "csharp.leap.do_not_use_is_leap_year", type: :essential

    guard_general_idioms!

    def call
      check_for_if_statements!
      check_number_of_checks!
    end

    private
    ### Checks ###

    # The rule is one boolean expression, so it needs no `if`. A C# pattern
    # can't stand for any statement, so this check looks for the node.
    def check_for_if_statements!
      found = false
      each_of_type(tree, "if_statement") { found = true }
      actionable!("csharp.leap.do_not_use_if_statement") if found
    end

    # The rule needs three checks of the year, so a solution that reads the
    # year more often repeats a check.
    # year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
    def check_number_of_checks!
      actionable!("csharp.leap.use_minimum_number_of_checks") if year && uses_of_year > 3
    end

    ### Questions ###

    memoize
    def leap_method = methods_in("Leap", "IsLeapYear").first

    def year = leap_method && parameter_names(leap_method).first
    def uses_of_year = names_in(leap_method[:body]).count(year)
  end
end
