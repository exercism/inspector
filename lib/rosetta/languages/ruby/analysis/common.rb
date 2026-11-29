# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Ruby::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      def guard_explicit_return! = guards << [:check_for_explicit_return!]
      def guard_indentation! = guards << [:check_indentation!]
      def guard_leftover_scaffolding! = guards << [:check_for_leftover_scaffolding!]
      def guard_self_before_method_call! = guards << [:check_for_self_before_method_call!]

      def reuse_comment = "ruby.general.reuse_method"
      def constant_comment = "ruby.general.magic_number"
    end

    private
    ### Checks ###

    # Ruby returns a method's last value, so a `return` there isn't needed.
    # With no methods given, it checks every method.
    def check_for_explicit_return!(*methods)
      methods = all_functions if methods.empty?
      actionable!("ruby.general.explicit_return") if methods.any? { |method| explicit_return?(method) }
    end

    def check_indentation!
      actionable!("ruby.general.incorrect_indentation") unless indented_in_steps_of?(2)
    end

    # Students often leave in the stub's `# raise` comments, a `debug` call,
    # or code below the class that they used to try the solution out.
    def check_for_leftover_scaffolding!
      leftover = code_comments.any? { |comment| comment.match?(/\A#\s*raise\b/) } ||
                 contains?(tree, "debug {{...}}") ||
                 tree.named_children.any? { |node| !%w[class module].include?(node.type) && !require?(node) }
      actionable!("ruby.general.leftover_scaffolding") if leftover
    end

    # `self.prep(layers)` inside the class works the same as `prep(layers)`.
    # A setter (`self.name = x`) and `self.class` need `self`, so they don't
    # count.
    def check_for_self_before_method_call!
      calls = count(tree, "self.{{_}}({{...}})", "self.{{_}}")
      needed = count(tree, "self.{{_}} = {{_}}") + source.scan(/\bself\.class\b/).size
      informative!("ruby.general.self_before_method_call") if calls > needed
    end

    ### Questions ###

    def require?(node) = matches?(node, "require {{_}}", "require_relative {{_}}")

    def all_functions
      found = []
      tree.each_descendant { |node| found << node if %w[method singleton_method].include?(node.type) }
      found
    end

    def function_name(method) = method.children.first&.text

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

    def explicit_return?(method) = returns_explicitly?(body(method))

    # Whether the node gives its value with `return`, including a `return`
    # at the end of each branch of a final `if` or `case`:
    #   if fast?
    #     return speed * 0.9
    #   else
    #     return speed
    #   end
    def returns_explicitly?(node)
      case node&.type
      when "return" then true
      when "body_statement", "then", "else" then returns_explicitly?(node.named_children.last)
      when "if", "unless", "case", "when"
        node.named_children.any? { |child| %w[then else when].include?(child.type) && returns_explicitly?(child) }
      else false
      end
    end

    def method_patterns(name, parameters) = ["def #{name}(#{parameters}); {{...}}; end", "def #{name}(#{parameters}) = {{_}}"]
  end
end
