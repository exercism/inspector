# docs/analysis.md defines the helpers in this file.
# The tests call TwoFer.two_fer with a name and without one, and expect an
# error for a name that isn't a string. The exercise teaches default
# arguments, guards, specs and interpolation, in one clause.
module Rosetta::Languages::Elixir::Analysis
  class TwoFer < Common
    guard_requires! "@spec {{...}}", comment: "elixir.solution.use_specification"
    guard_requires! '{{_}} \\\\ {{_}}', in: "two_fer", comment: "elixir.two-fer.use_default_param"
    guard_requires! "is_binary({{...}})", "is_bitstring({{...}})", comment: "elixir.two-fer.use_guards"
    guard_requires! '"One for #{{{_}}}, one for me."', comment: "elixir.two-fer.use_string_interpolation"
    guard_requires! "@moduledoc {{...}}", comment: "elixir.solution.use_module_doc", type: :informative
    guard_common_checks!

    def call
      check_for_function_header!
      check_for_helper_functions!
    end

    private
    ### Checks ###

    # A function with one clause can give its default in that clause, so it
    # doesn't need a header.
    def check_for_function_header!
      headers, clauses = definitions_named("two_fer").partition { |clause| body(clause).nil? }
      actionable!("elixir.two-fer.use_of_function_header") if headers.any? && clauses.one?
    end

    # One clause with a guard and a default argument needs no helper, such
    # as `defp greet(name), do: "One for #{name}, one for me."`.
    def check_for_helper_functions!
      helpers = all_functions.any? do |definition|
        definition[:target].text == "defp" && arity(definition) == 1 && body(definition)&.named_children&.one?
      end
      actionable!("elixir.two-fer.use_of_aux_functions") if helpers
    end
  end
end
