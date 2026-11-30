# Analysis

The analysis gives a student comments on their solution.
Every solution it sees has already passed its tests, so its comments are about making working code better: idioms, the concept the exercise teaches, reusing earlier code, and so on.

These tracks have an analysis: Bash, C#, Crystal, Elixir, Elm, Go, Java, JavaScript, Kotlin, Python, Ruby, Scala and TypeScript.
Every other track's `analysis` output gets the error `not_supported`.

This doc covers the `analysis` output and how to write an exercise's analysis.
[common.md](./common.md) covers the language folder and `GenerateAST`, and [code-patterns.md](./code-patterns.md) covers code patterns. The analysis shares both with the other outputs.

## The `analysis` output

The `analysis` output holds the comments for the student, and the analysis's version:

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

Each comment has a key, a type, and `params` if its text has any. The types mean:

- `essential`: the website soft-blocks the student until they address it.
- `actionable`: something in the solution should be made better.
- `informative`: information the student may use or ignore, such as an idea a concept exercise hasn't taught yet.
- `celebratory`: something the student did well.

The analysis reads the exercise's `.meta/config.json` from the request's `exercise_files`, to find the solution's main file, and only analyses that file.
The main file is the first file listed in `files.solution` that the student submitted, or else the student's first file.

If Rosetta can't generate the analysis, the output holds an error with the shape described in the README's "Deployment" section, and `error` is one of these reasons:

- `not_supported`: the track has no analysis.
- `parse_error`: the solution's main file doesn't parse.
- `internal_error`: the exercise's analysis raised an error.

## Versions

A language declares the analysis's `version` in `analysis/spec.rb`, and bumps it whenever the comments on any solution could change.
The analysis has its own version, so a change to it never makes the website represent the track's solutions again.

## The language's analysis folder

```
lib/rosetta/languages/ruby/analysis/
  spec.rb               # the version
  normalise.rb          # optional: rewrites that only the analysis needs
  common.rb             # Ruby::Analysis::Common, the language's helpers and guards
  general_exercise.rb   # the analysis of every exercise without its own folder
  type_of.rb            # any other file is a command that the checks call (here, C#'s)
  comments/             # the text of the comments shared by every exercise
    explicit_return.md
  lasagna/
    spec.rb             # Ruby::Analysis::Lasagna
    comments/           # the text of lasagna's own comments
  two_fer/
    spec.rb
    comments/
      splat_args.md
```

Each exercise with its own analysis has a folder named after its slug, such as `two_fer/` for two-fer, with its analysis in `spec.rb`.
An exercise without a folder gets `GeneralExercise`, from `general_exercise.rb`, which holds the checks that suit any exercise.
Any other file in `analysis/` holds a command that the checks call, such as C#'s `TypeOf` or Go's `VariableTypes`, which work out types from what the code states.
Keep that machinery out of `Common`: give each job its own command and its own test, so `Common` stays small.

A comment's key gives the path of its text. `ruby.two-fer.splat_args` is in `two_fer/comments/splat_args.md`, and `ruby.general.explicit_return` is in `comments/explicit_return.md`.
The website still reads comment text from `exercism/website-copy`, so the text here has to match it until the website reads it from Rosetta.

The engine runs the common stages on the main file, and then the analysis's own `Normalise` stage, if the language has one.
That stage only has to keep the code's meaning, such as Ruby's, which writes every way of defining a method on a class as `def self.name`, so one pattern finds it.
It can use the same verbs as the representation's `Normalise` (see [representation.md](./representation.md#verbs-for-normalise)).
The analysis keeps the imports, the student's names and the brackets that only group, and doesn't reorder the code.
The common stages take the comments out of the tree, but keep their text (see "Reading the source" below).

## Writing an exercise's analysis

Most exercises only need guards, which are one-line declarations of a check:

```ruby
module Rosetta::Languages::Ruby::Analysis
  class Lasagna < Common
    guard_explicit_return!
    guard_leftover_scaffolding!
    guard_self_before_method_call!
    guard_reuses! "preparation_time_in_minutes", in: "total_time_in_minutes"
    guard_constant_for! 2, in: "preparation_time_in_minutes"
  end
end
```

Each guard is independent of the others: none of them depends on another's result, and their order only sets the order of the comments.
An exercise that needs logic, such as two-fer, also defines `call`, which runs after the guards:

```ruby
def call
  check_structure!
  check_method_signature!
  check_for_single_statement_solution!
end
```

Each `check_…!` method gives comments with the comment methods below, and asks the solution questions, which are small methods with names such as `uses_string_concatenation?`.
Give each exercise's analysis a test file in `test/languages/<track>/`, such as `two_fer_analysis_test.rb`, with a solution that triggers each comment and one that doesn't.

## The engine's guards

These work in every language. `in:` names one function, or several, to look in. Without `in:`, a guard looks at the whole file.

- `guard_avoids! *patterns, in:, comment:, type:` gives the comment if any of the patterns appears.
- `guard_requires! *patterns, in:, comment:, type:` gives the comment if none of the patterns appears in one of the functions.
- `guard_reuses! *helpers, in:` gives the language's reuse comment for each helper that the function doesn't call, with `method` and `helper` as params.
- `guard_constant_for! number, in:` gives the language's magic-number comment if the number appears inside a function, where the exercise expects a named constant.

`type:` defaults to `:actionable`.
Each language's `Common` says how to find its functions (`all_functions` and `function_name`), and names its reuse and magic-number comments (`reuse_comment` and `constant_comment`).
A language can add guards of its own in `Common`, such as Ruby's `guard_explicit_return!` or Elixir's `guard_common_checks!`.

## Giving comments

- `essential!`, `actionable!`, `informative!` and `celebratory!` add a comment of that type, such as `actionable!("ruby.two-fer.splat_args", name_variable: splat_parameter)`. A param that is a node gives its code, such as `"name"`.
- An essential comment also ends the analysis, so a solution gets either one essential comment or any number of the others.
- `stop!` ends the analysis with the comments it has so far.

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

## Reading the source

The tree holds the code's meaning, which isn't always how the student wrote it: numbers are values, and comments are gone. These helpers read the source itself:

- `code_comments` gives the text of each comment in the main file, such as `"# TODO: tidy up"`. A check about comments reads these, so text inside a string never counts.
- `source_of(node)` gives the node's code as the student wrote it, such as `1e12` where the tree holds the number's value, for a comment that quotes it.
- `line_count(node)` gives how many lines of the source the node covers, such as a method's length.

A node that a stage built has no place in the source, so `source_of` gives the tree's text for it, and `line_count` gives nil.

## Ruby's helpers

Ruby's `Common` finds methods by name, and asks questions about a method passed to it:

- `has_module?(name)`, `has_method?(module, name)` and `has_singleton_method?(module, name)` say whether the solution defines them, and `find_module`, `find_method` and `find_singleton_method` give the node.
- `parameters(method, "{{name}} = {{default}}")` gives the bindings of the method's parameters, if they match the code.
- `body(method)` is the method's body, and `statements(method)` are its statements.
- `body_is?(method, *patterns)` says whether the body is one statement that matches a pattern, and `returns?(method, *patterns)` says the same, with or without a `return` in front of it.
- `explicit_return?(method)` says whether the method gives its value with `return`, including at the end of each branch of a final `if` or `case`.

An exercise names its own method in a question, such as two-fer's `def twofer_method = find_singleton_method("TwoFer", "two_fer")`, and passes it to these helpers.
