# docs/analysis.md defines the helpers in this file.
# The tests call TwoFer.two_fer with a name and without one.
module Rosetta::Languages::Ruby::Analysis
  class TwoFer < ExerciseAnalysis
    # Each check can end the analysis with an essential comment, so a check
    # only runs if the checks before it let the solution through.
    def call
      check_structure!
      check_method_signature!
      check_for_explicit_return!(twofer_method)
      check_indentation!
      check_for_single_statement_solution!
      check_for_conditional_on_default_argument!
      check_for_reassigned_parameter!
    end

    private
    ### Checks ###

    # Check first that nothing in the structure will stop the solution
    # passing the tests.
    def check_structure!
      essential!("ruby.general.no_target_module") unless has_module?("TwoFer")
      essential!("ruby.general.no_target_method") unless twofer_method
    end

    # Ask for one parameter with a default value, which the tests need.
    def check_method_signature!
      actionable!("ruby.two-fer.splat_args", name_variable: splat_parameter) if splat_parameter
      essential!("ruby.two-fer.missing_default_param") unless default_parameter
    end

    # One solution needs no comment, other than to show the student other
    # ways to build the string:
    #
    #   def self.two_fer(name = "you")
    #     "One for #{name}, one for me."
    #   end
    #
    # Many solutions are just as correct, but build the string with `+`,
    # `format` or `%`. They get a comment that introduces interpolation, in
    # case the student hasn't met it.
    def check_for_single_statement_solution!
      return unless default_is_you?

      informative!("ruby.two-fer.string_interpolation", name_variable:) if uses_string_interpolation?
      actionable!("ruby.two-fer.string_concatenation", name_variable:) if uses_string_concatenation?
      informative!("ruby.two-fer.kernel_format", name_variable:) if uses_kernel_format?
      informative!("ruby.two-fer.string_format", name_variable:) if uses_string_format?
    end

    # The most common mistake in two-fer is a conditional that checks
    # whether a name was passed in, such as `if name.nil?`, in place of a
    # default value. If the conditional tests the parameter, we can always
    # suggest "you" as the default. Any other conditional needs a mentor.
    def check_for_conditional_on_default_argument!
      if conditionals == 1 && conditional_on_parameter?
        actionable!("ruby.two-fer.incorrect_default_param")
      elsif conditionals.positive?
        essential!("ruby.two-fer.unexpected_conditional")
      end
    end

    # Some students give the parameter its value in the body, such as
    # `name ||= "you"`, in place of a default value.
    def check_for_reassigned_parameter!
      if reassignments == 1 && reassigns_parameter_to_you?
        actionable!("ruby.two-fer.reassigning_param")
      elsif reassignments.positive?
        essential!("ruby.two-fer.unexpected_reassignment")
      end
    end

    ### Questions ###

    memoize
    def twofer_method = find_singleton_method("TwoFer", "two_fer")

    def splat_parameter = parameters(twofer_method, "*{{name}}")&.fetch("name")
    def default_parameter = parameters(twofer_method, "{{name}} = {{default}}")
    def default_is_you? = !parameters(twofer_method, '{{name}} = "you"').nil?
    def name_variable = default_parameter.fetch("name")

    # "One for #{name}, one for me."
    def uses_string_interpolation? = returns?(twofer_method, '"One for #{{{name}}}, one for me."', bindings: default_parameter)

    # "One for " + name + ", one for me."
    def uses_string_concatenation? = returns?(twofer_method, '{{_}} + "{{_}}"')

    # format("One for %s, one for me.", name)
    def uses_kernel_format? = returns?(twofer_method, 'format("{{_}}", {{name}})', bindings: default_parameter)

    # "One for %s, one for me." % name
    def uses_string_format? = returns?(twofer_method, '"{{_}}" % {{name}}', bindings: default_parameter)

    # An `elsif` counts as part of its `if`.
    def conditionals = count(body(twofer_method), "if {{_}}; {{...}}; else; {{...}}; end")

    # if name
    # if !name
    # if name.nil?
    # if name == nil, or nil == name
    def conditional_on_parameter?
      contains?(body(twofer_method),
                "if {{name}}; {{...}}; else; {{...}}; end",
                "if !{{name}}; {{...}}; else; {{...}}; end",
                "if {{name}}.{{_}}({{...}}); {{...}}; else; {{...}}; end",
                "if {{name}} == {{_}}; {{...}}; else; {{...}}; end",
                "if {{name}} != {{_}}; {{...}}; else; {{...}}; end",
                "if {{default}} == {{name}}; {{...}}; else; {{...}}; end",
                "if {{default}} != {{name}}; {{...}}; else; {{...}}; end",
                bindings: default_parameter)
    end

    def reassignments = count(body(twofer_method), "{{_}} ||= {{_}}")
    def reassigns_parameter_to_you? = contains?(body(twofer_method), '{{name}} ||= "you"', bindings: default_parameter)
  end
end
