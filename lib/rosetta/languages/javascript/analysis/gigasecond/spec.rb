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

    # The readable ways to write a gigasecond. The patterns also match the
    # numbers in LARGE_NUMBER, which have a comment of their own.
    BILLION = ["1e9", "10 ** 9", "Math.pow(10, 9)"].freeze
    GIGASECOND = ["1e12", "10 ** 12", "Math.pow(10, 12)",
                  *BILLION.flat_map do |billion|
                    ["#{billion} * 1000", "1000 * #{billion}", "(#{billion}) * 1000", "1000 * (#{billion})"]
                  end].freeze

    # new Date(date.valueOf() + GIGASECOND)
    guard_avoids! "{{_}}.valueOf()", in: "gigasecond", comment: "javascript.gigasecond.dont_use_date_value",
                  type: :essential

    # export { gigasecond }
    guard_export_inline! "gigasecond", comment: "javascript.gigasecond.export_inline"

    def call
      check_signature!
      check_for_large_number!
      check_for_variable_constant!
      check_for_date_parse!
      check_for_seconds!
      check_for_number_in_function!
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

    # A constant at the top of the file names the gigasecond once, outside
    # the function.
    #   const gigasecond = (date) => new Date(date.getTime() + 10 ** 12);
    #   const gigasecond = (date) => { const GIGASECOND = 10 ** 12; ... };
    def check_for_number_in_function!
      number = gigasecond_numbers.first
      return unless number

      constant = local_variables(entry).find { |declarator| gigasecond_numbers.any? { |found| found.equal?(declarator[:value]) } }
      if constant
        actionable!("javascript.gigasecond.prefer_extracted_top_level_constant", name: constant[:name],
                                                                                 value: source_of(constant[:value]))
      else
        actionable!("javascript.gigasecond.prefer_top_level_constant", name: "GIGASECOND_IN_MS", value: source_of(number))
      end
    end

    ### Questions ###

    memoize
    def entry = function_named("gigasecond")

    # Each gigasecond written as a readable number in the function.
    memoize
    def gigasecond_numbers
      found = []
      entry&.each_descendant do |node|
        found << node if matches?(node, *GIGASECOND) && !source_of(node).gsub(/\s+/, " ").match?(LARGE_NUMBER)
      end
      found
    end
  end
end
