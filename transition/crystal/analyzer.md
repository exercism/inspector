# How Rosetta differs from the original Crystal analyzer

Rosetta analyses the 16 exercises covered by the original analyzer, with the same comment keys, params and types.
Ten of them have changes of their own, listed below.

## Every exercise

### Changes

Students no longer get Ameba's linter messages. The original analyzer ran Ameba on every solution and gave `crystal.ameba.error`, `crystal.ameba.warning` and `crystal.ameba.convention`. For example, a solution with an unused variable used to get `crystal.ameba.warning`, and now gets no comment for it. Students can run Ameba themselves.

## Castle-dinner

### Fixes

The following comments have changed:

- `crystal.castle-dinner.use_or` and `crystal.castle-dinner.uses_or` now look for `||` in `replace_drink`. The original analyzer never found `||`, so it gave `use_or` to every solution. For example, `check_drink?(drink) || "Apple juice"` used to get `crystal.castle-dinner.use_or`, and now gets `crystal.castle-dinner.uses_or`.
- `crystal.general.reuse` now fires on fewer solutions. It fires if the method doesn't use `check_drink?` anywhere. The original analyzer looked for a call to the helper, and always gave the comment for `check_drink?`.

## Chess-game

### Fixes

`crystal.general.reuse` now fires on fewer solutions. It fires if the method doesn't use the helper anywhere. The original analyzer looked for a call to the helper, so it always gave the comment for a constant such as `FILES` or `RANKS`. For example, a `valid_square?` with `RANKS.includes?(rank) && FILES.includes?(file)` used to get two reuse comments, for `Chess::FILES` and `Chess::RANKS`, and now gets none.

## Crystal-hunter

### Fixes

`crystal.crystal-hunter.true_false` now fires on more solutions. It also fires for `!=`, and for a boolean on the left. For example, `true == touching_crystal` used to get no comment, and now gets this one.

## Darts

### Fixes

The following comments now fire on more solutions:

- `crystal.darts.uses_hypot` now fires for a call to `Math.hypot`. The original analyzer gave it if a method was called on a variable named `hypot`. For example, `d = Math.hypot(x, y)` used to get no comment, and now gets this one.
- `crystal.darts.hypot` now also fires for `Math.sqrt`, which its text names. For example, `d = Math.sqrt(x * x + y * y)` used to get no comment, and now gets this one.

## Gigasecond

### Fixes

`crystal.gigasecond.pow` now fires on fewer solutions. It only fires for `10 ** 9` (or `10.0 ** 9`), because its text suggests writing the value as `1e9`. The original analyzer gave it for any `**`. For example, `(2 ** 3).seconds` used to get this comment, and now gets no comment.

## Leap

### Fixes

`crystal.leap.do_not_use_if_statement` now fires on more solutions, because it also fires for `unless`. For example, `unless year % 4 != 0` used to get no comment, and now gets this one.

## Navigation-computer

### Fixes

`crystal.navigation-computer.to_i` now fires on more solutions. It fires for any integer literal converted with `to_i`, `to_i64` or a similar method. The original analyzer only looked at the constants `NEPTUNE_DISTANCE`, `MARS_DISTANCE` and `ATMOSPHERE_DISTANCE`. For example, `123.to_i64` in a method used to get no comment, and now gets this one.

## Sieve

### Fixes

`crystal.sieve.do_not_use_div_rem` now fires on more solutions, because it also fires for `//`. For example, `n // d` used to get no comment, and now gets this one.

## Two-fer

### Fixes

`crystal.two-fer.incorrect_default_param` now fires on fewer solutions. It fires if the parameter's default isn't `"you"`. The original analyzer also gave it to a solution with no default. For example, a solution that overloads `two_fer` with one method that takes no parameter and one that takes `name` used to get this comment, and now gets no comment.

## Weighing-machine

### Changes

`crystal.weighing-machine.missing_method` is essential, so the analysis ends with the first one missing. The original analyzer gave all of the missing ones. For example, a class with `property weight` and hand-written `precision` and `metric=` methods used to get `missing_method` for `getter` and for `setter`, and now gets it only for `getter`.

### Fixes

`crystal.weighing-machine.missing_method` now fires on fewer solutions. It fires if the class doesn't use `getter precision`, `setter metric` or `property weight`. The original analyzer accepted any call with an argument named after the property.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- Linter output is no longer passed on.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
