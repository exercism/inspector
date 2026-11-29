# docs/analysis.md defines the helpers in this file.
# The tests call twoFer with a name and without one.
module Rosetta::Languages::JavaScript::Analysis
  class TwoFer < Common
    guard_stub_throw! "twoFer"

    # "One for " + name + ", one for me."
    guard_avoids! '"{{_}}" + {{_}}', '{{_}} + "{{_}}"', in: "twoFer", comment: "javascript.general.prefer_templated_strings"

    # if (name == undefined)
    guard_avoids! "{{_}} == {{_}}", "{{_}} != {{_}}", in: "twoFer", comment: "javascript.general.prefer_strict_equality"

    # export { twoFer }
    guard_avoids! "export { {{...}} }", comment: "javascript.two-fer.export_inline", type: :informative

    # The comment for `name || "you"`. TypeScript's key has `explicitly` where
    # this one has `explicity`.
    def self.explicit_default_comment = "javascript.two-fer.optimise_explicity_default_value"

    def call
      check_for_splat_args!
      check_for_falsy_default!
      check_for_conditional_on_parameter!
    end

    private
    ### Checks ###

    # The tests pass one name or none, so a rest parameter isn't needed.
    def check_for_splat_args!
      parameter = parameters(twofer).first
      return unless rest_parameter?(parameter)

      actionable!("#{track}.general.unexpected_splat_args", "splat-arg.name": parameter_name(parameter),
                                                             "parameter.type": splat_type(parameter))
    end

    # `name || "you"` relies on the parameter being undefined when no name
    # is passed in, where a default value says what it means.
    def check_for_falsy_default!
      falsy = falsy_default
      return unless falsy

      actionable!(self.class.explicit_default_comment, parameter: parameter_name(parameters(twofer).first) || "name",
                                                       maybe_undefined_expression: falsy)
    end

    # The most common mistake in two-fer is a conditional that checks
    # whether a name was passed in, such as `if (!name)`, in place of a
    # default value. If the function has one conditional, and it tests the
    # parameter, we can suggest "you" as the default.
    def check_for_conditional_on_parameter!
      conditionals = count_types(body(twofer), "if_statement", "ternary_expression")
      return unless conditionals == 1 && conditional_on_parameter?

      actionable!("#{track}.two-fer.optimise_default_value", parameter: parameter_bindings(twofer)["parameter"])
    end

    ### Questions ###

    memoize
    def twofer = function_named("twoFer")

    # JavaScript has no types, so a rest parameter's items have any type.
    def splat_type(_parameter) = "any"

    # The name in `name || "you"`, `name ?? "you"`, or nil.
    def falsy_default = find(body(twofer), '{{name}} || "you"', '{{name}} ?? "you"')&.then { |node| left_name(node) }

    def left_name(node)
      left = node[:left]
      left if left.type == "identifier"
    end

    # if (name)
    # if (!name)
    # if (name === undefined), or with `!==`, `==` or `!=`, either way round
    # name ? name : "you"
    def conditional_on_parameter?
      bindings = parameter_bindings(twofer)
      return false unless bindings

      conditional = find_type(body(twofer), "if_statement", "ternary_expression")
      test = conditional[:condition]
      test = test.named_children.first if test&.type == "parenthesized_expression"
      tests = %w[=== !== == !=].flat_map { |operator| ["{{parameter}} #{operator} {{_}}", "{{_}} #{operator} {{parameter}}"] }
      matches?(test, "{{parameter}}", "!{{parameter}}", *tests, bindings:)
    end
  end
end
