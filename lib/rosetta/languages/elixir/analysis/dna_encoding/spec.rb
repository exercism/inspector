# docs/analysis.md defines the helpers in this file.
# The exercise teaches recursion on charlists and bitstrings, with tail
# calls.
module Rosetta::Languages::Elixir::Analysis
  class DnaEncoding < Common
    guard_avoids!(*LIST_WALKS, comment: "elixir.dna-encoding.use_recursion", type: :essential)
    guard_common_checks!

    def call
      check_for_tail_calls!
    end

    private
    # A recursive function is tail-recursive if one of its clauses ends with
    # the call to itself. The comment lists the functions of each kind, such
    # as "`do_encode/2`", or "none".
    def check_for_tail_calls!
      recursive = functions_where { |definition, name, arity| contains?(body(definition), *self_calls(name, arity)) }
      tail = functions_where { |definition, name, arity| matches?(last_expression(definition), *self_calls(name, arity)) }
      others = recursive - tail
      return if others.empty? && tail.any?

      essential!("elixir.dna-encoding.use_tail_call_recursion",
                 non_tail_call_recursive_functions: listed(others), tail_call_recursive_functions: listed(tail))
    end

    # Each function's name and arity, such as "encode/1", if one of its
    # clauses meets the condition.
    def functions_where
      all_functions.filter_map do |definition|
        name = function_name(definition)
        arity = arity(definition)
        "#{name}/#{arity}" if name && yield(definition, name, arity)
      end.uniq
    end

    def self_calls(name, arity) = ["#{name}(#{(['{{_}}'] * arity).join(', ')})"]

    def listed(functions) = functions.empty? ? "none" : functions.map { |function| "`#{function}`" }.join(", ")
  end
end
