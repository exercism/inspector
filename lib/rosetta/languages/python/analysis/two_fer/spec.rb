# docs/analysis.md defines the helpers in this file.
# The tests call two_fer with a name and without one.
module Rosetta::Languages::Python::Analysis
  class TwoFer < Common
    # Ask for a default value for the name, which a solution with `*args`
    # does without. The name and the function can each have a type hint.
    guard_requires! "def two_fer({{...}}, {{_}}={{_}}, {{...}}):\n    {{...}}",
                    "def two_fer({{...}}, {{_}}={{_}}, {{...}}) -> {{_}}:\n    {{...}}",
                    "def two_fer({{...}}, {{_}}: {{_}} = {{_}}, {{...}}):\n    {{...}}",
                    "def two_fer({{...}}, {{_}}: {{_}} = {{_}}, {{...}}) -> {{_}}:\n    {{...}}",
                    in: "two_fer",
                    comment: "python.two-fer.no_def_arg",
                    type: :essential

    # A default value for the name makes an `if` unnecessary. The pattern
    # matches any number of `elif` clauses, and an `if` with no `else`.
    guard_avoids! "if {{_}}:\n    {{...}}\nelif {{...}}:\n    {{...}}\nelse:\n    {{...}}",
                  comment: "python.two-fer.conditionals"

    # Suggest an f-string or `str.format` in place of `+` or `%` on a string.
    # "One for " + name + ", one for me."
    # "One for %s, one for me." % name
    guard_avoids! '"{{_}}" + {{_}}', '{{_}} + "{{_}}"', comment: "python.two-fer.simple_concat"
    guard_avoids! '"{{_}}" % {{_}}', comment: "python.two-fer.percent_formatting"
  end
end
