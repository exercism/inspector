# docs/analysis.md defines the helpers in this file.
# The tests call gigasecond with a Date, and expect a new Date one
# gigasecond (10 ** 12 milliseconds) later.
module Rosetta::Languages::JavaScript::Analysis
  class Gigasecond < Common
    # A number such as 1000000000000 is hard to read, so the comment asks
    # for `10 ** 12` or `Math.pow(10, 12)`. The tree holds each number as its
    # value, where `1e12` and `1000000000000` are the same, so this reads the
    # source.
    LARGE_NUMBER = /(?<![\w.])(1000000000000|1000000000 \* 1000|1000 \* 1000000000|1000 \* 1000 \* 1000)(?![\w.])/

    # new Date(date.valueOf() + GIGASECOND)
    guard_avoids! "{{_}}.valueOf()", in: "gigasecond", comment: "javascript.gigasecond.dont_use_date_value",
                  type: :essential

    def call
      check_signature!
      check_for_large_number!
      check_for_variable_constant!
      check_for_date_parse!
      check_for_seconds!
    end

    private
    ### Checks ###

    # The tests pass one Date, so any other parameter will be undefined.
    def check_signature!
      actionable!("javascript.gigasecond.signature_not_optimal") if parameters(entry).size > 1
    end

    def check_for_large_number!
      literal = source.gsub(/\s+/, " ")[LARGE_NUMBER]
      actionable!("javascript.gigasecond.prefer_number_comprehension", literal:) if literal
    end

    # const GIGASECOND = 10 ** 12
    def check_for_variable_constant!
      kind, variable = top_level_variables_not_const.first
      informative!("javascript.general.prefer_const_over_let_and_var", kind:, name: variable[:name]) if variable
    end

    # Date.parse(date)
    def check_for_date_parse!
      return unless contains?(body(entry), "Date.parse({{...}})")

      essential!("javascript.gigasecond.dont_use_date_parse", "parameter.name": parameter_name(parameters(entry).first))
    end

    # `setSeconds` changes the Date that the test passes in, and `getSeconds`
    # only gives the seconds of the minute.
    def check_for_seconds!
      bindings = parameter_bindings(entry)
      return unless bindings

      if contains?(body(entry), "{{parameter}}.setSeconds({{...}})", bindings:)
        actionable!("javascript.gigasecond.prefer_side_effect_free_date")
      elsif contains?(body(entry), "{{parameter}}.getSeconds()", bindings:)
        essential!("javascript.gigasecond.dont_use_get_seconds")
      end
    end

    ### Questions ###

    memoize
    def entry = function_named("gigasecond")
  end
end
