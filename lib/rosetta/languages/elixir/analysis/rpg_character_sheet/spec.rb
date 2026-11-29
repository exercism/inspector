# docs/analysis.md defines the helpers in this file.
# The exercise teaches IO, and `run` asks the questions with the functions
# before it, then prints the character with `IO.inspect`. So the exercise
# leaves out the comment on debug functions.
module Rosetta::Languages::Elixir::Analysis
  class RpgCharacterSheet < Common
    guard_avoids_ending_with! ":ok", in: "welcome", comment: "elixir.rpg-character-sheet.welcome_ends_with_IO_puts"
    guard_calls! "welcome", "ask_name", "ask_class", "ask_level", in: "run",
      comment: "elixir.rpg-character-sheet.run_uses_other_functions"
    guard_requires! "IO.inspect({{_}}, [{{...}}, {:label, {{_}}}, {{...}}])", "IO.inspect([{{...}}, {:label, {{_}}}, {{...}}])",
      in: "run", comment: "elixir.rpg-character-sheet.IO_inspect_uses_label", type: :essential
    guard_common_checks! except: %i[debug_functions]
  end
end
