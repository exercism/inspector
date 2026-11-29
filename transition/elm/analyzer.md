Rosetta replaces `exercism/elm-analyzer` for Elm.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses the 24 exercises that the old analyzer covered with rules that a passing solution can trigger, with the same comment keys and types.

- Students no longer get the elm-review comments, such as `elm.common.no_unused.variables`, on any exercise.
- Students no longer get `elm.feedback_request`, or treasure-factory's comments on exact signatures.
- An essential comment ends the analysis, so a solution gets at most one.
- A rule that asks for a library function finds it only by its module's name after `import ... exposing (..)`.
- A rule that asks for an unqualified function, such as `max`, also accepts a record field with that name.

## Comments students no longer get

- No comment comes from the elm-review packages that the old analyzer ran on every exercise: `elm.common.no_unused.variables`, `elm.common.no_unused.parameters`, `elm.common.no_unused.patterns`, `elm.common.no_unused.custom_type_constructors`, `elm.common.no_unused.custom_type_constructor_args`, `elm.common.simplify`, `elm.common.no_debug` and `elm.common.camelCase`.
  A function with a `let` that binds a name it never uses got `elm.common.no_unused.variables`. Now it gets no comment.
- No comment asks for feedback on the other comments. The old analyzer added `elm.feedback_request` to every analysis with an essential or actionable comment.
  A blorkemon-cards `maxPower` written with `if` got `elm.blorkemon-cards.use_max` and `elm.feedback_request`. Now it gets only `elm.blorkemon-cards.use_max`.
- No comment compares treasure-factory's signatures with one exact signature: `elm.treasure-factory.do_not_change_given_signatures`, `elm.treasure-factory.incorrect_secureChest_signature` and `elm.treasure-factory.incorrect_uniqueTreasures_signature`.
  `secureChest : Chest t c -> Maybe (Chest t { c | securePassword : () })` got `elm.treasure-factory.incorrect_secureChest_signature`, because its type variables aren't called `treasure` and `conditions`. Now it gets no comment.

## Comments that fire differently

- An essential comment ends the analysis, so a solution gets at most one essential comment. The old analyzer gave all of them.
  A gotta-snatch-em-all solution with neither `Set.diff` in `extraCards` nor `Set.union` in `totalCards` got `elm.gotta-snatch-em-all.use_diff` and `elm.gotta-snatch-em-all.use_union`. Now it gets only `elm.gotta-snatch-em-all.use_diff`.
- A rule that asks for a library function, such as `Set.diff`, finds it when the module is imported under another name, or when the import exposes the function by name. If the module is imported with `exposing (..)`, the rule finds the function only when the code writes the module's name. The old analyzer looked up every name in the imported modules, so it found the function in all three cases.
  After `import Set exposing (..)`, `extraCards` written with a bare `diff` got no comment. Now it gets `elm.gotta-snatch-em-all.use_diff`. After `import Set as S`, `S.diff` still gets no comment.
- A rule that asks for an unqualified function, such as blorkemon-cards' `max`, also accepts a record field with that name.
  A `maxPower` that returns `(bounds card1.power card2.power).max`, from a helper that builds a record with a `max` field, got `elm.blorkemon-cards.use_max`. Now it gets no comment.
