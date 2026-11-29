# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Java::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    IFS = %w[if_statement].freeze
    CONDITIONALS = %w[if_statement ternary_expression].freeze
    LOOPS = %w[for_statement enhanced_for_statement while_statement do_statement].freeze

    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      def guard_main_method! = guards << [:check_for_main_method!]
      def guard_print_statements! = guards << [:check_for_print_statements!]
      def guard_todo_comments! = guards << [:check_for_todo_comments!]

      # Java code patterns can't stand for any statement, so these guards
      # look for statements by their type, in the named methods or, with no
      # `in:`, anywhere in the solution. An `if` with a ternary inside it
      # still gets one comment.
      #   guard_avoids_if! comment: "java.leap.avoid_if_statements"
      def guard_avoids_if!(comment:, type: :actionable, **where)
        guards << [:check_avoids_nodes!, IFS, where[:in], comment, type]
      end

      def guard_avoids_conditionals!(comment:, type: :actionable, **where)
        guards << [:check_avoids_nodes!, CONDITIONALS, where[:in], comment, type]
      end

      def guard_avoids_loops!(comment:, type: :actionable, **where)
        guards << [:check_avoids_nodes!, LOOPS, where[:in], comment, type]
      end

      # Ask for `+` in place of `String.format` or `formatted`, for exercises
      # that only join a few strings.
      def guard_string_concatenation!(**where)
        guard_avoids! "String.format({{...}})", "{{_}}.formatted({{...}})",
          comment: "java.general.prefer_string_concatenation", type: :informative, **where
      end

      def reuse_comment = "java.general.reuse_code"
    end

    private
    ### Checks ###

    # Students often add a `main` method, or print values, to try their
    # solution out, and leave it in once the tests pass.
    def check_for_main_method!
      essential!("java.general.do_not_use_main_method") if all_functions.any? { |method| main_method?(method) }
    end

    def check_for_print_statements!
      actionable!("java.general.avoid_print_statements") if contains?(tree, "System.out.{{_}}({{...}})", "System.err.{{_}}({{...}})")
    end

    # The stubs have `// TODO` comments, which are no longer true once the
    # tests pass. The tree has no comments, so this check reads the source.
    def check_for_todo_comments!
      actionable!("java.general.remove_todo_comments") if source.match?(%r{//.*TODO})
    end

    def check_avoids_nodes!(types, names, key, type)
      comment!(type, key) if scopes(names).any? { |scope| contains_type?(scope, *types) }
    end

    # Java's comment names its params `callingMethod` and `methodToCall`.
    def check_reuses!(helpers, name, key, type)
      method = function_named(name)
      return unless method

      helpers.each do |helper|
        comment!(type, key, callingMethod: name, methodToCall: helper) unless calls?(method, helper)
      end
    end

    ### Questions ###

    def all_functions
      found = []
      tree.each_descendant { |node| found << node if %w[method_declaration constructor_declaration].include?(node.type) }
      found
    end

    def function_name(method) = method[:name]&.text

    # Every method with this name, such as each `describe` overload.
    def methods_named(name) = all_functions.select { |method| function_name(method) == name }

    # The methods of the named class, without those of classes inside it.
    def methods_of(class_name)
      found = []
      tree.each_descendant do |node|
        next unless node.type == "class_declaration" && function_name(node) == class_name

        node[:body].children.each { |member| found << member if member.type == "method_declaration" }
      end
      found
    end

    def body(method) = method&.[](:body)
    def statements(method) = body(method)&.named_children.to_a
    def parameters(method) = method[:parameters].named_children

    def calls?(node, name) = !find(node, "#{name}({{...}})", "{{_}}.#{name}({{...}})").nil?

    def contains_type?(node, *types)
      found = false
      node&.each_descendant { |descendant| found ||= types.include?(descendant.type) }
      found
    end

    # The nodes inside the node, or the node itself, of one of the types.
    def nodes_of_type(node, *types)
      found = []
      node&.each_descendant { |descendant| found << descendant if types.include?(descendant.type) }
      found
    end

    # The modifiers and annotations before a method, such as `public` or
    # `@Override`.
    def modifiers(method) = method.children.find { |child| child.type == "modifiers" }&.children.to_a

    def main_method?(method)
      function_name(method) == "main" && method[:type]&.type == "void_type" &&
        modifiers(method).any? { |modifier| modifier.type == "static" }
    end

    # The text of each string literal in the node, without its quotes.
    def strings(node) = nodes_of_type(node, "literal").map(&:text)
  end
end
