Rosetta replaces `exercism/crystal-analyzer` for Crystal.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses the 16 exercises covered by the old analyzer, with the same comment keys, params and types.

- Students no longer get Ameba's linter messages (`crystal.ameba.*`).
- Several rules that the old analyzer gave to almost every solution now give their comment only when it applies, such as castle-dinner's `use_or` and chess-game's reuse comments.
- Some rules match more spellings, such as `unless` in leap and `//` in sieve.
- Some rules match less, such as gigasecond's `pow`, which needs `10 ** 9`.

## Comments students no longer get

- No comment passes on Ameba's messages. The old analyzer ran Ameba on every solution and gave `crystal.ameba.error`, `crystal.ameba.warning` and `crystal.ameba.convention`.
  A solution with an unused variable got `crystal.ameba.warning`. Now it gets no comment for it.

## Comments that fire differently

- `crystal.general.reuse` is given if the method doesn't use the helper anywhere. The old analyzer looked for a call to the helper, so it always gave the comment for a constant, such as chess-game's `FILES` and `RANKS`, and for castle-dinner's `check_drink?`.
  A chess-game `valid_square?` with `RANKS.includes?(rank) && FILES.includes?(file)` got two reuse comments, for `Chess::FILES` and `Chess::RANKS`. Now it gets none.
- Castle-dinner's `use_or` and `uses_or` look for `||` in `replace_drink`. The old analyzer never found `||`, so it gave `use_or` to every solution.
  `check_drink?(drink) || "Apple juice"` got `crystal.castle-dinner.use_or`. Now it gets `crystal.castle-dinner.uses_or`.
- Darts' `uses_hypot` is given for a call to `Math.hypot`. The old analyzer gave it if a method was called on a variable named `hypot`. Darts' `hypot` is now also given for `Math.sqrt`, which its text names.
  `d = Math.hypot(x, y)` got no comment. Now it gets `crystal.darts.uses_hypot`. `d = Math.sqrt(x * x + y * y)` got no comment. Now it gets `crystal.darts.hypot`.
- Gigasecond's `pow` is given only for `10 ** 9` (or `10.0 ** 9`), because its text suggests writing the value as `1e9`. The old analyzer gave it for any `**`.
  `(2 ** 3).seconds` got `crystal.gigasecond.pow`. Now it gets no comment.
- Navigation-computer's `to_i` is given for any integer literal converted with `to_i`, `to_i64` or a similar method. The old analyzer only looked at the constants `NEPTUNE_DISTANCE`, `MARS_DISTANCE` and `ATMOSPHERE_DISTANCE`.
  `123.to_i64` in a method got no comment. Now it gets `crystal.navigation-computer.to_i`.
- Two-fer's `incorrect_default_param` is given if the parameter's default isn't `"you"`. The old analyzer also gave it to a solution with no default.
  A solution that overloads `two_fer` with one method that takes no parameter and one that takes `name` got `crystal.two-fer.incorrect_default_param`. Now it gets no comment.
- Crystal-hunter's `true_false` is also given for `!=`, and for a boolean on the left.
  `true == touching_crystal` got no comment. Now it gets `crystal.crystal-hunter.true_false`.
- Leap's `do_not_use_if_statement` is also given for `unless`.
  `unless year % 4 != 0` got no comment. Now it gets `crystal.leap.do_not_use_if_statement`.
- Sieve's `do_not_use_div_rem` is also given for `//`.
  `n // d` got no comment. Now it gets `crystal.sieve.do_not_use_div_rem`.
- Weighing-machine's `missing_method` is given if the class doesn't use `getter precision`, `setter metric` or `property weight`. The comment is essential, so the analysis ends with the first one missing. The old analyzer gave all of the missing ones, and accepted any call with an argument named after the property.
  A class with `property weight` and hand-written `precision` and `metric=` methods got `missing_method` for `getter` and for `setter`. Now it gets it only for `getter`.

