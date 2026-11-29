# docs/analysis.md defines the helpers in this file.
# The tests call decodedValue with a list of colors, and expect the value of
# the first two.
module Rosetta::Languages::JavaScript::Analysis
  class ResistorColorDuo < Common
    # export { decodedValue }
    guard_export_inline! "decodedValue", comment: "javascript.resistor-color-duo.export_inline"

    # Number.parseInt(`${tens}${ones}`)
    guard_avoids! "parseInt({{...}})", "Number.parseInt({{...}})", in: "decodedValue",
                  comment: "javascript.resistor-color-duo.prefer_number_over_parse"

    def call
      check_signature!
      check_for_loop!
      check_for_digits_string!
      check_for_indexes!
      check_for_local_list!
    end

    private
    ### Checks ###

    # The tests pass one list, so any other parameter will be undefined.
    def check_signature!
      essential!("javascript.resistor-color-duo.signature_not_optimal") if parameters(entry).size > 1
    end

    def check_for_loop!
      current = loop_in(body(entry))
      actionable!("javascript.resistor-color-duo.use_array_comprehensions", current:) if current
    end

    # Number(`${tens}${ones}`) can be `tens * 10 + ones`.
    def check_for_digits_string!
      return if maps?
      return unless contains?(body(entry), "Number({{_}})", "parseInt({{...}})", "Number.parseInt({{...}})")
      return unless contains?(body(entry), "`${{{_}}}${{{_}}}`")

      actionable!("javascript.resistor-color-duo.use_math_instead_of_type_juggling")
    end

    # A parameter such as `[tens, ones]` names the two colors, where
    # `colors[0]` and `colors[1]` only number them.
    def check_for_indexes!
      bindings = parameter_bindings(entry)
      return if maps? || !bindings || parameters(entry).first.type != "identifier"
      return unless contains?(body(entry), "{{parameter}}[0]", bindings:) && contains?(body(entry), "{{parameter}}[1]", bindings:)

      informative!("javascript.resistor-color-duo.destructuring_in_parameter", parameter: bindings["parameter"])
    end

    # A list or object declared inside the function is built again on every
    # call, where a constant at the top of the file is built once.
    #   const decodedValue = (colors) => { const COLORS = ["black", ...]; ... };
    def check_for_local_list!
      signature = outline(entry)
      constant = local_variables(entry).find { |declarator| %w[array object].include?(declarator[:value]&.type) }
      return unless signature && constant

      actionable!("javascript.resistor-color-duo.prefer_extracted_top_level_constant", name: constant[:name], value: "...",
                                                                                       "method.signature": signature)
    end

    ### Questions ###

    memoize
    def entry = function_named("decodedValue")

    def maps? = contains?(body(entry), "{{_}}.map({{...}})", "{{_}}.reduce({{...}})")
  end
end
