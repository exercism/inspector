# docs/analysis.md defines the helpers in this file.
# The tests call colorCode with a color, and read the COLORS list.
module Rosetta::Languages::JavaScript::Analysis
  class ResistorColor < Common
    # if (COLORS.includes(color))
    guard_avoids! "{{_}}.includes({{...}})", in: "colorCode", comment: "javascript.resistor-color.use_implicit_includes",
                  type: :essential

    # The tests only pass colors in lower case.
    guard_avoids! "{{_}}.toLowerCase()", in: "colorCode", comment: "javascript.resistor-color.dont_normalise_inputs"

    def call
      check_signature!
      check_for_index_search!
      check_for_export_list!
    end

    private
    ### Checks ###

    # The tests pass one color, so any other parameter will be undefined.
    def check_signature!
      essential!("javascript.resistor-color.signature_not_optimal") if parameters(entry).size > 1
    end

    # `indexOf` finds the color's index, which is its code, so the function
    # needs no search of its own.
    def check_for_index_search!
      if contains?(body(entry), "{{_}}.findIndex({{...}})")
        essential!("javascript.resistor-color.use_index_of", current: ".findIndex(...)")
      elsif (current = loop_in(body(entry)))
        essential!("javascript.resistor-color.use_array_comprehensions", current:)
      end
    end

    # export { COLORS, colorCode }
    def check_for_export_list!
      return unless exported_in_list?("colorCode") || exported_in_list?("COLORS")

      method = outline(entry)
      constant = declaration_of("COLORS")
      return unless method && constant&.span

      informative!("javascript.resistor-color.export_inline", "method.signature": method,
                                                              "constant.signature": source_of(constant))
    end

    ### Questions ###

    memoize
    def entry = function_named("colorCode")
  end
end
