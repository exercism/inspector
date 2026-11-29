# docs/analysis.md defines the helpers in this file.
module Rosetta::Languages::Crystal::Analysis
  class Common < Rosetta::Engine::ExerciseAnalysis
    ### Guards ###

    # Each guard turns on one of the checks below for the exercise. The
    # checks run before the exercise's `call`.
    class << self
      # A comment if the named method doesn't use the helper, which is a
      # method or a constant. The comment gives the two as `item_1` and
      # `item_2`, as the student would write them.
      #   guard_reuse! "nickname", in: "move_message", item_1: "Chess.move_message", item_2: "Chess.nickname"
      def guard_reuse!(helper, item_1:, item_2:, type: :actionable, **where)
        guards << [:check_reuse!, helper, where.fetch(:in), { item_1:, item_2: }, type]
      end

      # A comment if an `if`, `unless` or `?:` appears in the named methods,
      # or, with no `in:`, anywhere in the solution.
      #   guard_avoids_conditionals! in: "leap?", comment: "crystal.leap.do_not_use_if_statement"
      def guard_avoids_conditionals!(comment:, type: :actionable, **where)
        guards << [:check_avoids_conditionals!, where[:in], comment, type]
      end
    end

    private
    ### Checks ###

    # A constant's name starts with a capital, so the comment calls the
    # helper a constant or a function from its name.
    def check_reuse!(helper, name, items, type)
      function = function_named(name)
      return if function.nil? || leaves(function).any? { |leaf| leaf.text == helper }

      concept = helper.match?(/\A[A-Z]/) ? "constant" : "function"
      comment!(type, "crystal.general.reuse", concept:, **items)
    end

    # The modifier forms (`x if y`) are already `if` blocks, and an `elsif`
    # sits inside its `if`.
    def check_avoids_conditionals!(names, key, type)
      found = scopes(names).any? { |scope| contains_type?(scope, "if", "unless", "conditional") }
      comment!(type, key) if found
    end

    ### Questions ###

    def all_functions
      found = []
      tree.each_descendant { |node| found << node if node.type == "method_def" }
      found
    end

    def function_name(method) = method[:name]&.text

    def contains_type?(node, *types)
      found = false
      node.each_descendant { |descendant| found ||= types.include?(descendant.type) }
      found
    end

    # The value given to a parameter by default, or nil.
    #   def two_fer(name = "you")  ->  "you"
    def default_value(param) = param.children.reverse.find { |child| child.field == "default" && child.named? }

    def params(method) = method[:params]&.named_children.to_a
  end
end
