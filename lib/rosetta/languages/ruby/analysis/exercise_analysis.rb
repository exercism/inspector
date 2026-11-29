# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Ruby::Analysis
  class ExerciseAnalysis < Rosetta::Engine::ExerciseAnalysis
    private
    ### Checks ###

    # Ruby returns a method's last value, so a `return` there isn't needed.
    def check_for_explicit_return!(method)
      actionable!("ruby.general.explicit_return") if explicit_return?(method)
    end

    def check_indentation!
      actionable!("ruby.general.incorrect_indentation") unless indented_in_steps_of?(2)
    end

    ### Questions ###

    def has_module?(name) = !find_module(name).nil?
    def has_method?(module_name, name) = !find_method(module_name, name).nil?
    def has_singleton_method?(module_name, name) = !find_singleton_method(module_name, name).nil?

    def find_module(name) = find(tree, "class #{name}; {{...}}; end", "module #{name}; {{...}}; end")
    def find_method(module_name, name) = find(find_module(module_name), *method_patterns(name, "{{...}}"))
    def find_singleton_method(module_name, name) = find(find_module(module_name), *method_patterns("self.#{name}", "{{...}}"))

    # The bindings of a method's parameters, if they match the
    # code, such as `parameters(method, "*{{name}}")`.
    def parameters(method, code) = match(method, *method_patterns("self.{{_}}", code))

    def body(method) = method&.[](:body)
    def statements(method) = body(method)&.children.to_a

    # Whether the body is one statement that matches one of the codes.
    def body_is?(method, *codes, bindings: {}) = statements(method).one? && matches?(statements(method).first, *codes, bindings:)

    # Whether the body is one statement that returns the value of one of
    # the codes, with or without `return`.
    def returns?(method, *codes, bindings: {}) = body_is?(method, *codes, *codes.map { |code| "return #{code}" }, bindings:)

    def explicit_return?(method) = matches?(statements(method).last, "return {{...}}")

    def method_patterns(name, parameters) = ["def #{name}(#{parameters}); {{...}}; end", "def #{name}(#{parameters}) = {{_}}"]
  end
end
