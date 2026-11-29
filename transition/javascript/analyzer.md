# How Rosetta differs from the original JavaScript analyzer

Rosetta analyses the same eight exercises as the original analyzer: two-fer, gigasecond, resistor-color, resistor-color-duo, lasagna, annalyns-infiltration, elyses-analytic-enchantments and vehicle-purchase.
Every other exercise now gets one general check: `javascript.general.remove_stub_throw` (essential) if a function still has the stub's `throw new Error("Please implement ...")` after the student's code. The 18 other exercises with an original analysis only gave an exemplar celebration, which the website will do for every track instead.

Most comments now look only for the code they talk about, so they fire on many more solutions. The original analyzer gave them only to a solution close to its one expected shape.

## Every exercise

### Changes

The 16 exercises that only had the exemplar comment have no analysis, and nor do freelancer-rates and poetry-club-door-policy. The 16 are amusement-park, bird-watcher, coordinate-transformation, elyses-destructured-enchantments, elyses-enchantments, elyses-looping-enchantments, elyses-transformative-enchantments, factory-sensors, high-score-board, lasagna-master, lucky-numbers, mixed-juices, nullability, ozans-playlist, pizza-order and translation-service. For example, an amusement-park solution identical to the exemplar used to get `javascript.general.exemplar`, and now gets no comment. These 18 analyses only gave the exemplar celebration, which the website will do for every track, or comments on failing code.

Students no longer get these comments in any exercise:

- `javascript.general.no_named_export`, `javascript.general.no_parameter`, `javascript.general.no_value_returned` and `javascript.general.error_captured_no_source`, which only fired on a failing solution. For example, a two-fer `export const twoFer = () => 'One for you, one for me.';` used to get `javascript.general.no_parameter`, and now gets no comment. Students only see the analysis once their tests pass, so these never reached anyone.
- `javascript.general.unexpected_parameter`, which only explained a referral to a mentor. For example, `export const gigasecond = (date = new Date()) => new Date(date.getTime() + 1e12);` used to get this comment, and now gets none. The website no longer reads the analysis's status, so there is no referral to explain.

## Two-fer

### Changes

Students no longer get `javascript.two-fer.redirect_incorrect_string_template`, which only explained a referral to a mentor. The website no longer reads the analysis's status, so there is no referral to explain.

### Fixes

The following comments now fire on more solutions:

- `javascript.general.prefer_strict_equality` fires for `==` or `!=` anywhere in `twoFer`. The original analyzer only looked at an `if` on the parameter. For example, this function used to get only `javascript.two-fer.optimise_default_value`, and now also gets `javascript.general.prefer_strict_equality`:
  ```javascript
  export function twoFer(name) {
    const who = name == null ? 'you' : name;
    return `One for ${who}, one for me.`;
  }
  ```
- `javascript.general.prefer_templated_strings` fires for `+` with a string anywhere in `twoFer`. The original analyzer only gave it to a one-line solution with `'you'` as the default. For example, this function used to get no comment, and now gets `javascript.general.prefer_templated_strings`:
  ```javascript
  export function twoFer(name = 'you') {
    const greeting = 'One for ' + name;
    return greeting + ', one for me.';
  }
  ```
  `export const twoFer = (name) => 'One for ' + (name || 'you') + ', one for me.';` used to get only `javascript.two-fer.optimise_explicity_default_value`, and now also gets `javascript.general.prefer_templated_strings`.
- `javascript.two-fer.optimise_default_value` fires if `twoFer` has one `if` or ternary and it tests the parameter. For a ternary, the original analyzer looked at its branches, and Rosetta looks at its test, as for an `if`. For example, `export const twoFer = (name) => name ? 'One for ' + name + ', one for me.' : 'One for you, one for me.';` used to get no comment, and now gets `javascript.two-fer.optimise_default_value` and `javascript.general.prefer_templated_strings`.
- `javascript.two-fer.optimise_explicity_default_value` also fires for `name ?? 'you'`, which does the same as `name || 'you'`. For example, `` export const twoFer = (name) => `One for ${name ?? 'you'}, one for me.`; `` used to get no comment, and now gets this one.
- `javascript.two-fer.export_inline` fires for any `export { }` list. The original analyzer only gave it to a solution it approved. For example, this function used to get only `javascript.two-fer.optimise_default_value`, and now also gets `javascript.two-fer.export_inline`:
  ```javascript
  function twoFer(name) {
    if (!name) name = 'you';
    return `One for ${name}, one for me.`;
  }
  export { twoFer };
  ```

## Gigasecond

### Changes

The following comments now fire on more solutions:

- `javascript.gigasecond.prefer_top_level_constant` fires if `gigasecond` has a gigasecond written as `10 ** 12`, `Math.pow(10, 12)`, `1e12` or a product such as `1e9 * 1000`. The original analyzer only gave it if the file had no constant at the top. For example, this solution used to get no comment, and now gets this one with `value: 10 ** 12`:
  ```javascript
  const MS_PER_SECOND = 1000;
  export const gigasecond = (date) => new Date(date.getTime() + 10 ** 12);
  ```
- `javascript.gigasecond.prefer_extracted_top_level_constant` fires if `gigasecond` declares a variable with one of those numbers as its value. The original analyzer also only gave it if the file had no constant at the top.
- `javascript.gigasecond.export_inline` fires if an `export { }` list exports `gigasecond`. The original analyzer only gave it to a solution it approved. For example, this solution used to get only `javascript.gigasecond.dont_use_date_parse`, and now also gets `javascript.gigasecond.export_inline` with `method.signature: function gigasecond(date) ...`:
  ```javascript
  const GIGASECOND = 1e12;
  function gigasecond(date) {
    return new Date(Date.parse(date) + GIGASECOND);
  }
  export { gigasecond };
  ```

### Fixes

`javascript.general.prefer_const_over_let_and_var` now fires on more solutions. It fires for any variable declared at the top of the file with `let` or `var`. The original analyzer only checked the constant that holds the gigasecond. For example, this solution used to get no comment, and now gets this one with `name: calls`:

```javascript
const GIGASECOND = 1e12;
let calls = 0;
export const gigasecond = (date) => { calls++; return new Date(date.getTime() + GIGASECOND); };
```

`javascript.gigasecond.prefer_number_comprehension` now gives the number as written. For a top-level constant, the original analyzer gave the constant's name. For example, `const GIGASECOND = 1000000000 * 1000;` used to get the comment with `literal: GIGASECOND`, and now gets `literal: 1000000000 * 1000`.

## Resistor-color

### Changes

`javascript.resistor-color.export_inline` now fires on more solutions. It fires if an `export { }` list exports `colorCode` or `COLORS`. The original analyzer only gave it to a solution it approved. For example, this solution used to get only `javascript.resistor-color.dont_normalise_inputs`, and now also gets `javascript.resistor-color.export_inline`:

```javascript
const COLORS = ['black', 'brown'];
const colorCode = (color) => COLORS.indexOf(color.toLowerCase());
export { COLORS, colorCode };
```

## Resistor-color-duo

### Changes

Students no longer get these comments:

- `javascript.resistor-color-duo.limit_number_of_colors` and `javascript.resistor-color-duo.must_declare_function`, which only fired on a failing solution.
- `must_optimise_helper`, `must_use_a_helper`, `must_add_missing_call` and `expected_different_call`, which measured how far a solution was from the exemplar. For example, `export const decodedValue = (colors) => Number(colors.slice(0, 2).map((c) => COLORS.indexOf(c)).join(''));` used to get `javascript.resistor-color-duo.must_use_a_helper`, and now gets no comment. These comments flagged correct solutions written another way, and mentors and representation feedback cover the approach.

The following comments now fire on more solutions:

- `javascript.resistor-color-duo.prefer_extracted_top_level_constant` fires if `decodedValue` declares a variable with a list or an object as its value. The original analyzer only gave it if the file had no list or object at the top. For example, this solution used to get no comment, and now gets this one with `name: CODES`:
  ```javascript
  export const COLORS = ['black', 'brown', 'red'];
  export function decodedValue([tens, ones]) {
    const CODES = { black: 0, brown: 1, red: 2 };
    return CODES[tens] * 10 + CODES[ones];
  }
  ```
- `javascript.resistor-color-duo.export_inline` fires if an `export { }` list exports `decodedValue`. The original analyzer only gave it to a solution it approved. For example, this solution used to get no `javascript.resistor-color-duo.export_inline`, and now gets it as well as `javascript.resistor-color-duo.prefer_number_over_parse` and `javascript.resistor-color-duo.use_math_instead_of_type_juggling`:
  ```javascript
  export const COLORS = ['black', 'brown'];
  const decodedValue = ([tens, ones]) => Number.parseInt(`${COLORS.indexOf(tens)}${COLORS.indexOf(ones)}`);
  export { decodedValue };
  ```

### Fixes

`javascript.resistor-color-duo.destructuring_in_parameter` now fires on more solutions. It fires if `decodedValue` uses `colors[0]` and `colors[1]` of a plain parameter, without `map` or `reduce`. The original analyzer only gave it to a solution of its expected shape, with a helper function. For example, `export const decodedValue = (colors) => COLORS.indexOf(colors[0]) * 10 + COLORS.indexOf(colors[1]);` used to get no comment, and now gets this one.

## Lasagna

### Fixes

`javascript.general.replace_magic_with_identifier` now fires on fewer solutions. It fires for `40` in `remainingMinutesInOven` and `2` in `preparationTimeInMinutes`. The original analyzer also gave the `2` version to a `preparationTimeInMinutes` with no `2`, if it had another shape than `layers * CONSTANT`. For example, `return layers + layers;` in `preparationTimeInMinutes` used to get the comment with `literal: 2`, and now gets no comment.

`javascript.lasagna.must_call_preparation_time_in_minutes` now fires on more solutions. It fires whenever `totalTimeInMinutes` doesn't call `preparationTimeInMinutes`. The original analyzer only reached it when the other two functions had their exact expected shapes. For example, a solution with `return layers * 2;` in `preparationTimeInMinutes` and `return l * 2 + m;` in `totalTimeInMinutes` used to get only `javascript.general.replace_magic_with_identifier`, and now also gets `javascript.lasagna.must_call_preparation_time_in_minutes`.

`javascript.general.prefer_const_over_let_and_var` still checks only `EXPECTED_MINUTES_IN_OVEN`.

## Annalyns-infiltration

### Changes

Students no longer get `javascript.annalyns-infiltration.must_not_use_bitwise`, which only fired on a failing solution.

### Fixes

`javascript.annalyns-infiltration.must_not_use_literals` now fires on more solutions. It fires for `true` or `false` anywhere in the four functions. The original analyzer only looked at the first literal in each function. For example, `export function canSpy(k, a, p) { return k + a + p > 0 || k === true; }` used to get no comment, because its first literal is `0`, and now gets this one.

## Vehicle-purchase

### Fixes

The following comments now fire on fewer solutions, because they fire only on the code their text describes:

- `javascript.vehicle-purchase.use_if_else` fires if a function's first `if` has no `else`, which is the early return its text describes. The original analyzer also gave it to a function with no `if`, such as one with a ternary.
- `javascript.vehicle-purchase.avoid_duplicate_literal_usage` fires if `chooseVehicle` has " is clearly the better choice." more than once. The original analyzer meant to check that, but gave the comment to any `chooseVehicle` with two literals.

For example, this `chooseVehicle` used to get both comments, and now gets none:

```javascript
export function chooseVehicle(a, b) {
  return (a.localeCompare(b) < 0 ? a : b) + ' is clearly the better choice.';
}
```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
