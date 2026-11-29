# docs/analysis.md defines the helpers in this file.
# The exercise builds each function from the one before, and prints the
# pair with a multiline string.
module Rosetta::Languages::Elixir::Analysis
  class HighSchoolSweetheart < Common
    guard_calls! "first_letter", in: "initial", comment: "elixir.high-school-sweetheart.function_reuse"
    guard_calls! "initial", in: "initials", comment: "elixir.high-school-sweetheart.function_reuse"
    guard_calls! "initials", in: "pair", comment: "elixir.high-school-sweetheart.function_reuse"
    guard_common_checks!

    # Read the source, because GenerateAST writes a heredoc as a string.
    def call
      actionable!("elixir.high-school-sweetheart.multiline_string") unless source.include?('"""') || source.include?("'''")
    end
  end
end
