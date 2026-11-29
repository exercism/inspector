Rosetta replaces `exercism/javascript-analyzer` for JavaScript.
[The README](../README.md#analyzer) lists the differences that apply to every language.

- Rosetta analyses two-fer, gigasecond, resistor-color, resistor-color-duo, lasagna, annalyns-infiltration, elyses-analytic-enchantments and vehicle-purchase, as the old analyzer did. The 18 other exercises with an old analysis get no comments.
- Most comments now look only for the code they talk about, so they fire on many more solutions. The old analyzer gave them only to a solution close to its one expected shape.
- The comments that compared a solution with one expected shape, or only explained a referral to a mentor, are gone.
- Six comments that quoted part of the student's code, such as `gigasecond.prefer_top_level_constant`, are gone.
- Lasagna's "magic 2", vehicle-purchase's `use_if_else` and `avoid_duplicate_literal_usage` now fire only on the code their text describes.

## Comments students no longer get

- The 16 exercises that only had the exemplar comment have no analysis, and nor do freelancer-rates and poetry-club-door-policy. These are amusement-park, bird-watcher, coordinate-transformation, elyses-destructured-enchantments, elyses-enchantments, elyses-looping-enchantments, elyses-transformative-enchantments, factory-sensors, high-score-board, lasagna-master, lucky-numbers, mixed-juices, nullability, ozans-playlist, pizza-order and translation-service.
  An amusement-park solution identical to the exemplar got `javascript.general.exemplar`. Now it gets no comment.
- The other comments that only fire on a failing solution are gone: `general.no_named_export`, `general.no_parameter`, `general.no_value_returned`, `general.error_captured_no_source`, `resistor-color-duo.limit_number_of_colors`, `resistor-color-duo.must_declare_function` and `annalyns-infiltration.must_not_use_bitwise`.
  `export const twoFer = () => 'One for you, one for me.';` got `javascript.general.no_parameter`. Now it gets no comment.
- Resistor-color-duo's comments on how far a solution is from the exemplar are gone: `must_optimise_helper`, `must_use_a_helper`, `must_add_missing_call` and `expected_different_call`.
  `export const decodedValue = (colors) => Number(colors.slice(0, 2).map((c) => COLORS.indexOf(c)).join(''));` got `javascript.resistor-color-duo.must_use_a_helper`. Now it gets no comment.
- The comments that only explained a referral to a mentor are gone: `general.unexpected_parameter` and `two-fer.redirect_incorrect_string_template`.
  `export const gigasecond = (date = new Date()) => new Date(date.getTime() + 1e12);` got `javascript.general.unexpected_parameter`. Now it gets no comment.
- The comments with a param that quotes the student's code are gone: `gigasecond.export_inline`, `resistor-color.export_inline` and `resistor-color-duo.export_inline` (which quote the function's signature), and `gigasecond.prefer_top_level_constant`, `gigasecond.prefer_extracted_top_level_constant` and `resistor-color-duo.prefer_extracted_top_level_constant` (which quote the value).
  `export const gigasecond = (date) => new Date(date.getTime() + 1e12);` got `javascript.gigasecond.prefer_top_level_constant`. Now it gets no comment.
  This resistor-color solution got `javascript.resistor-color.export_inline`. Now it gets no comment:
  ```javascript
  const COLORS = ['black', 'brown'];
  const colorCode = (color) => COLORS.indexOf(color);
  export { COLORS, colorCode };
  ```

## Comments that fire differently

- Two-fer's `general.prefer_strict_equality` fires for `==` or `!=` anywhere in `twoFer`. The old analyzer only looked at an `if` on the parameter.
  This function got only `javascript.two-fer.optimise_default_value`. Now it also gets `javascript.general.prefer_strict_equality`:
  ```javascript
  export function twoFer(name) {
    const who = name == null ? 'you' : name;
    return `One for ${who}, one for me.`;
  }
  ```
- Two-fer's `general.prefer_templated_strings` fires for `+` with a string anywhere in `twoFer`. The old analyzer only gave it to a one-line solution with `'you'` as the default.
  This function got no comment. Now it gets `javascript.general.prefer_templated_strings`:
  ```javascript
  export function twoFer(name = 'you') {
    const greeting = 'One for ' + name;
    return greeting + ', one for me.';
  }
  ```
  `export const twoFer = (name) => 'One for ' + (name || 'you') + ', one for me.';` got only `javascript.two-fer.optimise_explicity_default_value`. Now it also gets `javascript.general.prefer_templated_strings`.
- Two-fer's `two-fer.optimise_default_value` fires if `twoFer` has one `if` or ternary and it tests the parameter. For a ternary, the old analyzer looked at its branches, and Rosetta looks at its test, as for an `if`.
  `export const twoFer = (name) => name ? 'One for ' + name + ', one for me.' : 'One for you, one for me.';` got no comment. Now it gets `javascript.two-fer.optimise_default_value` and `javascript.general.prefer_templated_strings`.
- Two-fer's `two-fer.optimise_explicity_default_value` also fires for `name ?? 'you'`, which does the same as `name || 'you'`.
  `` export const twoFer = (name) => `One for ${name ?? 'you'}, one for me.`; `` got no comment. Now it gets `javascript.two-fer.optimise_explicity_default_value`.
- Two-fer's `two-fer.export_inline` fires for any `export { }` list. The old analyzer only gave it to a solution it approved.
  This function got only `javascript.two-fer.optimise_default_value`. Now it also gets `javascript.two-fer.export_inline`:
  ```javascript
  function twoFer(name) {
    if (!name) name = 'you';
    return `One for ${name}, one for me.`;
  }
  export { twoFer };
  ```
- Gigasecond's `general.prefer_const_over_let_and_var` fires for any variable declared at the top of the file with `let` or `var`. The old analyzer only checked the constant that holds the gigasecond. Lasagna's still checks only `EXPECTED_MINUTES_IN_OVEN`.
  This solution got no `javascript.general.prefer_const_over_let_and_var`. Now it gets it with `name: calls`:
  ```javascript
  const GIGASECOND = 1e12;
  let calls = 0;
  export const gigasecond = (date) => { calls++; return new Date(date.getTime() + GIGASECOND); };
  ```
- Gigasecond's `gigasecond.prefer_number_comprehension` gives the number as written. For a top-level constant, the old analyzer gave the constant's name.
  `const GIGASECOND = 1000000000 * 1000;` got the comment with `literal: GIGASECOND`. Now it gets `literal: 1000000000 * 1000`.
- Lasagna's `general.replace_magic_with_identifier` fires for `40` in `remainingMinutesInOven` and `2` in `preparationTimeInMinutes`. The old analyzer also gave the `2` version to a `preparationTimeInMinutes` with no `2`, if it had another shape than `layers * CONSTANT`.
  `return layers + layers;` in `preparationTimeInMinutes` got the comment with `literal: 2`. Now it gets no comment.
- Lasagna's `lasagna.must_call_preparation_time_in_minutes` fires whenever `totalTimeInMinutes` doesn't call `preparationTimeInMinutes`. The old analyzer only reached it when the other two functions had their exact expected shapes.
  A solution with `return layers * 2;` in `preparationTimeInMinutes` and `return l * 2 + m;` in `totalTimeInMinutes` got only `javascript.general.replace_magic_with_identifier`. Now it also gets `javascript.lasagna.must_call_preparation_time_in_minutes`.
- Annalyns-infiltration's `annalyns-infiltration.must_not_use_literals` fires for `true` or `false` anywhere in the four functions. The old analyzer only looked at the first literal in each function.
  `export function canSpy(k, a, p) { return k + a + p > 0 || k === true; }` didn't get the comment, because its first literal is `0`. Now it gets `javascript.annalyns-infiltration.must_not_use_literals`.
- Resistor-color-duo's `resistor-color-duo.destructuring_in_parameter` fires if `decodedValue` uses `colors[0]` and `colors[1]` of a plain parameter, without `map` or `reduce`. The old analyzer only gave it to a solution of its expected shape, with a helper function.
  `export const decodedValue = (colors) => COLORS.indexOf(colors[0]) * 10 + COLORS.indexOf(colors[1]);` didn't get the comment. Now it gets `javascript.resistor-color-duo.destructuring_in_parameter`.
- Vehicle-purchase's `vehicle-purchase.use_if_else` fires if a function's first `if` has no `else`, which is the early return its text describes. The old analyzer also gave it to a function with no `if`, such as one with a ternary.
  Vehicle-purchase's `vehicle-purchase.avoid_duplicate_literal_usage` fires if `chooseVehicle` has " is clearly the better choice." more than once. The old analyzer meant to check that, but gave the comment to any `chooseVehicle` with two literals.
  This `chooseVehicle` got `javascript.vehicle-purchase.use_if_else` and `javascript.vehicle-purchase.avoid_duplicate_literal_usage`. Now it gets no comment:
  ```javascript
  export function chooseVehicle(a, b) {
    return (a.localeCompare(b) < 0 ? a : b) + ' is clearly the better choice.';
  }
  ```
