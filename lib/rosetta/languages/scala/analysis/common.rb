# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Scala::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # Scala gives a method the value of its last expression, so it needs
      # no `return`.
      def guard_unnecessary_return! = guard_avoids!("return {{_}}", comment: "scala.general.unnecessary_return")

      # Students often leave in a `main` or a `println` that they used to try
      # the solution out. Any use of the names counts, so `Console.println`
      # does too.
      def guard_main_function! = guards << [:check_for_main_function!]
      def guard_console_writes! = guard_avoids_names!("println", "print", comment: "scala.general.do_not_write_to_console")

      # A comment if a method of this name has no return type.
      def guard_return_type!(name) = guards << [:check_return_type!, name]

      # A comment if the solution has a node of one of the types, such as
      # `:if_expression`.
      def guard_avoids_nodes!(*types, comment:) = guards << [:check_avoids_nodes!, types.map(&:to_s), comment]

      # A comment if one of the names appears anywhere in the solution.
      def guard_avoids_names!(*names, comment:) = guards << [:check_avoids_names!, names, comment]

      # A comment if one of the strings appears anywhere in the solution.
      #   guard_avoids_strings! "Alice", comment: "scala.general.hard_coded_test_cases"
      def guard_avoids_strings!(*values, comment:) = guards << [:check_avoids_strings!, values, comment]
    end

    private
    ### Checks ###

    def check_for_main_function!
      actionable!("scala.general.has_main_function") if function_named("main")
    end

    def check_return_type!(name)
      untyped = all_functions.any? { |function| function_name(function) == name && !function[:return_type] }
      actionable!("scala.general.no_return_type") if untyped
    end

    def check_avoids_nodes!(types, key)
      actionable!(key) if nodes(tree).any? { |node| types.include?(node.type) }
    end

    def check_avoids_names!(names, key)
      actionable!(key) if leaves(tree).any? { |leaf| leaf.type == "identifier" && names.include?(leaf.text) }
    end

    def check_avoids_strings!(values, key)
      actionable!(key) if strings(tree).any? { |string| values.include?(string.text) }
    end

    ### Questions ###

    def all_functions = nodes(tree).select { |node| node.type == "function_definition" }
    def function_name(function) = function[:name]&.text

    # The values of the strings in the node. GenerateAST writes each string
    # as a `literal` of its value: "you"  ->  you
    def strings(node) = leaves(node).select { |leaf| leaf.type == "literal" }

    # The default values of the parameters of the methods of this name.
    def default_values(name)
      functions = all_functions.select { |function| function_name(function) == name }
      functions.flat_map { |function| nodes(function).filter_map { |node| node[:default_value] if node.type == "parameter" } }
    end

    def nodes(node)
      found = []
      node.each_descendant { |descendant| found << descendant }
      found
    end
  end
end
