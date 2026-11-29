# How Rosetta differs from the original Python analyzer

Rosetta analyses two-fer, which is the only exercise with rules of its own in the original analyzer.
The original analyzer also ran Pylint on every exercise, and Rosetta doesn't.

## Two-fer

The four comments keep their keys and their types. `python.two-fer.no_def_arg` is essential, and the other three are actionable.

`python.two-fer.conditionals` hasn't changed. It fires on any `if` statement in the file, and a conditional expression (`a if b else c`) gets no comment.

### Changes

These comments are removed:

- `python.two-fer.wrong_def_arg`, which fired as an essential comment on any default value other than `"you"`. For example, a solution with `name=None` and an `if` passes the tests, and used to get the essential `wrong_def_arg` as well as `conditionals`. Now it gets only `conditionals`. The comment flagged correct solutions written another way.
- `python.two-fer.no_method`, `python.two-fer.no_return` and `python.general.malformed_code`, which only fired on code that fails the tests. Students only see the analysis once their tests pass, so these never reached anyone. A file that doesn't parse now gets the error `parse_error`.

### Fixes

The following comments now fire on fewer solutions:

- `python.two-fer.simple_concat` now needs a `+` with a string on one side, and `python.two-fer.percent_formatting` needs a `%` with a string on its left. The original analyzer fired on every `+` and `%`. For example, `n = 1 + 2` and `m = 7 % 3` in a solution that builds its string with an f-string used to get both comments, and now get neither.
- `python.two-fer.simple_concat` and `python.two-fer.percent_formatting` now appear at most once each. The original analyzer could add a copy of the comment for each `+` or `%`.
- `python.two-fer.no_def_arg` now needs `two_fer` itself to have a default value. The original analyzer accepted a default value on any function in the file, so a helper such as `def helper(x="you")` used to stop the comment.

## Other exercises

### Changes

Students no longer get any comments on the other exercises. The original analyzer gave them:

- The `python.pylint.*` comments, which passed on Pylint's own messages. For example, `for i in range(3):` used to get `python.pylint.convention`, because the original analyzer's Pylint settings disallowed the name `i`. Students can run Pylint themselves.
- `python.general.general_recommendations`, a list of ten general Python tips, which a few exercises, such as black-jack, gave when Pylint found nothing to say. We'll use consistent rules in the website for nudges like this.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Comments that pass on a general linter's output are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
