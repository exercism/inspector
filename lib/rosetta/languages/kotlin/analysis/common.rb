# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Kotlin::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # A comment if a function of this name has a node of one of the types,
      # such as `:if_expression`.
      #   guard_avoids_nodes! :for_statement, in: "twofer", comment: "kotlin.two_fer.use_loop"
      def guard_avoids_nodes!(*types, comment:, **where)
        guards << [:check_avoids_nodes!, types.map(&:to_s), where.fetch(:in), comment]
      end
    end

    private
    ### Checks ###

    def check_avoids_nodes!(types, name, key)
      found = functions_named(name).any? { |function| nodes(function).any? { |node| types.include?(node.type) } }
      actionable!(key) if found
    end

    ### Questions ###

    def all_functions = nodes(tree).select { |node| node.type == "function_declaration" }
    def function_name(function) = function.children.find { |child| child.type == "simple_identifier" }&.text
    def functions_named(name) = all_functions.select { |function| function_name(function) == name }

    def parameters(function) = parameter_list(function)&.children.to_a.select { |child| child.type == "parameter" }

    # The default value of the parameter, or nil. The grammar puts it after
    # the parameter, beside it in the list:
    # (name: String = "you")  ->  (function_value_parameters (parameter name String) = "you")
    def default_value(function, parameter)
      items = parameter_list(function).children
      after = items[(items.index { |item| item.equal?(parameter) } + 1)..]
      after.first&.text == "=" ? after[1] : nil
    end

    # Whether the node is a string with no interpolation and this value.
    def string?(node, value) = node&.type == "literal" && node.quoted && node.text == value

    def parameter_list(function) = function.children.find { |child| child.type == "function_value_parameters" }

    def nodes(node)
      found = []
      node.each_descendant { |descendant| found << descendant }
      found
    end
  end
end
