# docs/analysis.md defines the helpers in this file.
# The exercise teaches charlists, and asks for them in place of strings.
module Rosetta::Languages::Elixir::Analysis
  class GermanSysadmin < Common
    # The code points of the characters in the exercise, such as 97 for `?a`.
    CODE_POINTS = /(?<![?\w])(223|228|246|252|95|97|122)(?!\w)/

    guard_avoids! "to_string({{...}})", "Kernel.to_string", "to_charlist({{...}})", "Kernel.to_charlist", "String.{{_}}",
      "<<{{...}}>>", comment: "elixir.german-sysadmin.no_string", type: :essential
    guard_requires! "case {{...}}", comment: "elixir.german-sysadmin.use_case", type: :essential
    guard_common_checks!

    def call
      check_for_code_points_as_integers!
    end

    private
    # Read the source, because GenerateAST writes `?a` as 97.
    def check_for_code_points_as_integers!
      actionable!("elixir.solution.no_integer_literal") if source.match?(CODE_POINTS)
    end
  end
end
