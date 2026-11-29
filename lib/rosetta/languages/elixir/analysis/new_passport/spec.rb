# docs/analysis.md defines the helpers in this file.
# The exercise teaches `with`, and its `else` for the errors.
module Rosetta::Languages::Elixir::Analysis
  class NewPassport < Common
    guard_requires! "with {{...}}", in: "get_new_passport", comment: "elixir.new-passport.use_with", type: :essential
    guard_requires! "with {{...}} do {{...}} else {{_}}; {{...}} end", in: "get_new_passport",
      comment: "elixir.new-passport.use_with_else", type: :essential
    guard_common_checks!
  end
end
