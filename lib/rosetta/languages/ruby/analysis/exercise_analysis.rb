# docs/analysis.md defines the helpers in this file.
# The tests of most exercises call one method on a class or module, such as
# TwoFer.two_fer. An exercise's analysis names them in TARGET_MODULE and
# TARGET_METHOD, and asks about the method with the questions here.
module Rosetta::Languages::Ruby::Analysis
  class ExerciseAnalysis < Rosetta::Engine::ExerciseAnalysis
    private
    ### Flow ###

    # Ask for no `return` before any other comment, because Ruby returns
    # the method's last value.
    def approve_if_implicit_return!(type, key, **params)
      actionable!("ruby.general.explicit_return") if explicit_return?

      approve_if_indented!(type, key, **params)
    end

    # Ask for two-space indentation before any other comment.
    def approve_if_indented!(type = nil, key = nil, **params)
      actionable!("ruby.general.incorrect_indentation") unless indented_in_steps_of?(2)

      type ? send(:"#{type}!", key, **params) : approve!
    end

    ### Questions ###

    memoize
    def target_module
      name = self.class::TARGET_MODULE
      find(tree, "class #{name}; {{...}}; end", "module #{name}; {{...}}; end")
    end

    memoize
    def target_method = find(target_module, *method_patterns("{{...}}"))

    # The bindings of the target method's parameters, if they match the
    # code, such as `parameters("*{{name}}")`.
    def parameters(code) = match(target_method, *method_patterns(code))

    def body = target_method&.[](:body)
    def statements = body&.children.to_a

    # Whether the body is one statement that matches one of the codes.
    def body_is?(*codes, bindings: {}) = statements.one? && matches?(statements.first, *codes, bindings:)

    # Whether the body is one statement that returns the value of one of
    # the codes, with or without `return`.
    def returns?(*codes, bindings: {}) = body_is?(*codes, *codes.map { |code| "return #{code}" }, bindings:)

    def explicit_return? = matches?(statements.last, "return {{...}}")

    def method_patterns(parameters)
      name = self.class::TARGET_METHOD
      ["def self.#{name}(#{parameters}); {{...}}; end", "def self.#{name}(#{parameters}) = {{_}}"]
    end
  end
end
