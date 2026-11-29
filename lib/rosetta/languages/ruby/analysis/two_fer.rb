# docs/analysis.md defines the helpers in this file.
# The tests call TwoFer.two_fer with a name and without one.
module Rosetta::Languages::Ruby::Analysis
  class TwoFer < ExerciseAnalysis
    TARGET_MODULE = "TwoFer".freeze
    TARGET_METHOD = "two_fer".freeze

    def call
      check_structure!
      check_method_signature!
      check_for_single_statement_solution!
      check_for_conditional_on_default_argument!
      check_for_reassigned_parameter!
      refer_to_mentor!
    end

    private
    ### Checks ###

    def check_structure!
      essential!("ruby.general.no_target_module") unless target_module
      essential!("ruby.general.no_target_method") unless target_method
    end

    # Ask for one parameter with a default value.
    def check_method_signature!
      actionable!("ruby.two-fer.splat_args", name_variable: splat_parameter) if splat_parameter
      essential!("ruby.two-fer.missing_default_param") unless default_parameter
    end

    # Suggest other ways to build the string, for a method that builds it
    # in one statement, with "you" as the default.
    def check_for_single_statement_solution!
      return unless default_is_you?

      approve_if_implicit_return!(:informative, "ruby.two-fer.string_interpolation", name_variable:) if uses_string_interpolation?
      approve_if_implicit_return!(:actionable, "ruby.two-fer.string_concatenation", name_variable:) if uses_string_concatenation?
      approve_if_implicit_return!(:informative, "ruby.two-fer.kernel_format", name_variable:) if uses_kernel_format?
      approve_if_implicit_return!(:informative, "ruby.two-fer.string_format", name_variable:) if uses_string_format?
    end

    # Suggest "you" as the default, in place of a conditional that puts it
    # in. Leave a method with several conditionals, or any other
    # conditional, to a mentor.
    def check_for_conditional_on_default_argument!
      return unless conditionals.positive?

      refer_to_mentor! if conditionals > 1
      actionable!("ruby.two-fer.incorrect_default_param") if conditional_on_parameter?
      refer_to_mentor!
    end

    # Suggest the default value, in place of `name ||= "you"`. Leave a
    # method with any other `||=` to a mentor.
    def check_for_reassigned_parameter!
      return unless reassignments.positive?

      refer_to_mentor! if reassignments > 1
      actionable!("ruby.two-fer.reassigning_param") if reassigns_parameter_to_you?
      refer_to_mentor!
    end

    ### Questions ###

    def splat_parameter = parameters("*{{name}}")&.fetch("name")
    def default_parameter = parameters("{{name}} = {{default}}")
    def default_is_you? = !parameters('{{name}} = "you"').nil?
    def name_variable = default_parameter.fetch("name")

    def uses_string_interpolation? = returns?('"One for #{{{name}}}, one for me."', bindings: default_parameter)
    def uses_string_concatenation? = returns?('{{_}} + "{{_}}"')
    def uses_kernel_format? = returns?('format("{{_}}", {{name}})', bindings: default_parameter)
    def uses_string_format? = returns?('"{{_}}" % {{name}}', bindings: default_parameter)

    # An `elsif` counts as part of its `if`.
    def conditionals = count(body, "if {{_}}; {{...}}; else; {{...}}; end")

    def conditional_on_parameter?
      contains?(body,
                "if {{name}}; {{...}}; else; {{...}}; end",
                "if !{{name}}; {{...}}; else; {{...}}; end",
                "if {{name}}.{{_}}({{...}}); {{...}}; else; {{...}}; end",
                "if {{name}} == {{_}}; {{...}}; else; {{...}}; end",
                "if {{name}} != {{_}}; {{...}}; else; {{...}}; end",
                "if {{default}} == {{name}}; {{...}}; else; {{...}}; end",
                "if {{default}} != {{name}}; {{...}}; else; {{...}}; end",
                bindings: default_parameter)
    end

    def reassignments = count(body, "{{_}} ||= {{_}}")
    def reassigns_parameter_to_you? = contains?(body, '{{name}} ||= "you"', bindings: default_parameter)
  end
end
