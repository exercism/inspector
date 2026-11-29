# docs/analysis.md defines the helpers in this file.
# The exercise teaches multiple function clauses, guards and default
# arguments, with `compare/2`.
module Rosetta::Languages::Elixir::Analysis
  class GuessingGame < Common
    guard_requires! '{{_}} \\\\ {{_}}', in: "compare", comment: "elixir.guessing-game.use_default_argument", type: :essential
    guard_avoids! "if {{...}}", "case {{...}}", "cond {{...}}",
      comment: "elixir.guessing-game.use_multiple_clause_functions", type: :essential
    guard_common_checks!

    def call
      essential!("elixir.guessing-game.use_guards") if definitions_named("compare").none? { |clause| guarded?(clause) }
    end
  end
end
