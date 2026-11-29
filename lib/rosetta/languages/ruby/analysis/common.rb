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

      # guard_reuses! "preparation_time_in_minutes", in: "total_time_in_minutes"
      def guard_reuses!(helper, **where) = guards << [:check_reuses!, helper, where.fetch(:in)]

      # guard_constant_for! 221, or with `in:` to look in one method only.
      def guard_constant_for!(number, **where) = guards << [:check_constant_for!, number, where[:in]]
    end

    private
    ### Checks ###

    # Ruby returns a method's last value, so a `return` there isn't needed.
    # With no methods given, it checks every method.
    def check_for_explicit_return!(*methods)
      methods = all_methods if methods.empty?
      actionable!("ruby.general.explicit_return") if methods.any? { |method| explicit_return?(method) }
    end

    def check_indentation!
      actionable!("ruby.general.incorrect_indentation") unless indented_in_steps_of?(2)
    end

    # Students often leave in the stub's `# raise` comments, a `debug` call,
    # or code below the class that they used to try the solution out.
    def check_for_leftover_scaffolding!
      leftover = source.match?(/^\s*#\s*raise\b/) ||
                 contains?(tree, "debug {{...}}") ||
                 tree.named_children.any? { |node| !%w[class module].include?(node.type) }
      actionable!("ruby.general.leftover_scaffolding") if leftover
    end

    # `self.prep(layers)` inside the class works the same as `prep(layers)`.
    # A setter (`self.name = x`) needs `self`, so it doesn't count.
    def check_for_self_before_method_call!
      calls = count(tree, "self.{{_}}({{...}})", "self.{{_}}")
      setters = count(tree, "self.{{_}} = {{_}}")
      informative!("ruby.general.self_before_method_call") if calls > setters
    end

    # A method that works something out again, when an earlier method
    # already does it: `layers * 2 + actual` in place of
    # `preparation_time_in_minutes(layers) + actual`.
    def check_reuses!(helper, method_name)
      method = method_named(method_name)
      return unless method
      return if leaves(body(method)).any? { |leaf| leaf.text == helper }

      actionable!("ruby.general.reuse_method", method: method_name, helper:)
    end

    # A number the exercise expects to be named, such as 221 cars per hour.
    # Only numbers inside methods count, so `CARS_PER_HOUR = 221` is fine.
    def check_constant_for!(number, method_name)
      methods = method_name ? [method_named(method_name)].compact : all_methods
      used = methods.any? { |method| leaves(body(method)).any? { |leaf| leaf.text == number.to_s } }
      actionable!("ruby.general.magic_number", number:) if used
    end

    ### Questions ###

    def all_methods
      found = []
      tree.each_descendant { |node| found << node if %w[method singleton_method].include?(node.type) }
      found
    end

    def method_named(name) = all_methods.find { |method| method.children.first&.text == name }

    def leaves(node)
      found = []
      node&.each_descendant { |descendant| found << descendant if descendant.leaf? }
      found
    end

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
