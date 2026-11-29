# Analysis

The analysis gives a student comments on their solution, in the analyzers' comment format.
Each exercise has its own analysis, which is a list of checks. Each check asks questions about the solution, answered with code patterns, and can end the analysis with a comment.
Only Ruby has an analysis so far, so every other track's `analysis` output gets the error `not_supported`.

This doc covers the `analysis` output and how to write an exercise's analysis.
[common.md](./common.md) covers the language folder and `GenerateAST`, and [code-patterns.md](./code-patterns.md) covers code patterns. The analysis shares both with the other outputs.

## The `analysis` output

The `analysis` output holds the comments for the student, in the analyzers' comment format, and the analysis's version:

```json
{
  "analysis": {
    "comments": [
      { "comment": "ruby.two-fer.string_format", "params": { "name_variable": "name" }, "type": "informative" }
    ],
    "version": 1
  }
}
```

Each comment has a key, a type (`essential`, `actionable`, `informative` or `celebratory`), and `params` if its text has any.
The analysis comes from the exercise given in `exercise_slug`, and an exercise with no analysis gets no comments.
The analysis reads the exercise's `.meta/config.json` from the request's `exercise_files`, to find the solution's main file.
This is the first file listed in `files.solution` that the student submitted, or else the student's first file.

If Rosetta can't generate the analysis, the output holds an error with the shape described in the README's "Deployment" section, and `error` is one of these reasons:

- `not_supported`: the track has no analysis.
- `parse_error`: the solution's main file doesn't parse.
- `internal_error`: the exercise's analysis raised an error.

## Versions

A language declares the analysis's `version` in `analysis/spec.rb`, and bumps it whenever the comments on any solution could change.
The analysis has its own version, so a change to it never makes the website represent the track's solutions again.

## How the analysis runs

The engine runs the common stages on the solution's main file, and then the analysis's own `Normalise` stage, in `analysis/normalise.rb`.
That stage only has to keep the code's meaning, such as Ruby's, which writes every way of defining a method on a class as `def self.name`.
It can use the same verbs as the representation's `Normalise` (see [representation.md](./representation.md#verbs-for-normalise)).
Before adding a rewrite to it, check that no check needs the spelling it removes.
The analysis keeps the imports and the student's names, and doesn't reorder the code.

Each exercise has a class in `analysis/`, named after its slug, such as `analysis/two_fer.rb` for two-fer.
It subclasses the language's `ExerciseAnalysis`, in `analysis/exercise_analysis.rb`, which holds the questions and flow helpers shared by every exercise in the language.
That class subclasses the engine's `Rosetta::Engine::ExerciseAnalysis`.

```ruby
module Rosetta::Languages::Ruby::Analysis
  class Leap < ExerciseAnalysis
    TARGET_MODULE = "Year".freeze
    TARGET_METHOD = "leap?".freeze

    def call
      check_for_standard_library!
      refer_to_mentor!
    end

    private
    def check_for_standard_library!
      actionable!("ruby.leap.std_lib") if uses_standard_library?
    end

    def uses_standard_library? = contains?(body, "Date.leap?({{...}})", "Date.gregorian_leap?({{...}})")
  end
end
```

`call` runs the checks in order.
Each check is a bang method that either ends the analysis or returns, so the next check runs only if the earlier ones left the solution open.
If no check ends the analysis, `call` ends with `refer_to_mentor!`.
Each check asks the solution questions, which are small methods with names such as `uses_standard_library?`, and keeps the flow in plain `if` and `unless`.
A question answers by matching code patterns (see [code-patterns.md](./code-patterns.md)) against the tree, or against a part of it found by another question, such as the target method's body.
So a question about the body only describes the body, and doesn't repeat the method around it.
Give each exercise's analysis a test file in `test/languages/<track>/`, such as `two_fer_analysis_test.rb`.

## Ending the analysis

The analysis ends at the first of these calls, and returns its comment, if it has one.

- `essential!`, `actionable!`, `informative!` and `celebratory!` end the analysis with a comment of that type, such as `actionable!("ruby.two-fer.splat_args", name_variable: splat_parameter)`. A param that is a node gives its code, such as `"name"`.
- `approve!` ends the analysis with no comment, for a solution that needs none.
- `refer_to_mentor!` ends the analysis with no comment, for a mentor to look at.

## Asking questions

Each of these helpers takes a node and one or more code patterns, and holds if any of the patterns matches.
Every pattern matches exactly, so `{{_}} + "{{_}}"` matches an addition of an item and a string, and nothing else.

- `match(node, *patterns)` gives the bindings of the first pattern that matches the node itself, or nil. The bindings give the code matched by each word in the pattern, so `match(method, "def self.two_fer({{name}} = {{default}}); {{...}}; end")` gives the parameter as `"name"`.
- `matches?(node, *patterns)` says whether a pattern matches the node itself.
- `find(node, *patterns)` gives the first node inside the node, or the node itself, matched by a pattern, or nil.
- `contains?(node, *patterns)` says whether a pattern matches any node inside the node.
- `count(node, *patterns)` counts the nodes inside the node matched by a pattern. A match inside another match doesn't count, so an `elsif` counts as part of its `if`.
- `indented_in_steps_of?(2)` says whether the main file is indented with spaces, in steps of two.

Each helper takes `bindings:`, and a word in the pattern must then match the same code as the same word in the bindings.
So `contains?(body, "if {{name}}; {{...}}; else; {{...}}; end", bindings: default_parameter)` holds for a conditional on the method's parameter.
A `{{_}}` or `{{...}}` never has to match another one.

## Ruby's shared helpers

Ruby's `ExerciseAnalysis` reads `TARGET_MODULE` and `TARGET_METHOD` from the exercise's class, such as `"TwoFer"` and `"two_fer"`, and gives these questions:

- `target_module` is the first class or module with the target name.
- `target_method` is the first `def self.<name>` in the target module.
- `parameters("{{name}} = {{default}}")` gives the bindings of the target method's parameters, if they match the code.
- `body` is the target method's body, and `statements` are its statements.
- `body_is?(*patterns)` says whether the body is one statement that matches a pattern.
- `returns?(*patterns)` says the same, with or without a `return` in front of the statement.
- `explicit_return?` says whether the body's last statement is a `return`.

It also gives two flow helpers, which hold the checks that come before many comments:

- `approve_if_indented!(type, key, **params)` ends the analysis with `ruby.general.incorrect_indentation` if the file isn't indented in steps of two, and otherwise with the comment given. With no comment, it approves the solution.
- `approve_if_implicit_return!(type, key, **params)` ends the analysis with `ruby.general.explicit_return` if the body ends with a `return`, and otherwise works like `approve_if_indented!`.
