# JavaScript's transition

This file says how the JavaScript outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old JavaScript representer (`exercism/javascript-representer`), which parsed the solution with typescript-estree, renamed its identifiers and printed it again as code.
It matches what the old representer did, apart from the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and these differences:

- Export lists (`export { a }`), `module.exports = { a }` and declarations that only `require` modules are dropped, with the imports. The `export` keyword is dropped too, so `export function f` and `function f` followed by `export { f }` get the same representation. The old representer kept all of them.
- Empty statements, such as the second `;` of `x = 1;;`, are dropped. The old representer printed each one. The empty parts of a `for`, as in `for (;; i++)`, stay.
- The escapes of a template string are read, so `` `a\nb` `` and `"a\nb"` get the same representation. The old representer printed a template's escapes as written, and a string's escapes as their values.
- Only the common escapes are read (`\n`, `\t`, `\r`, `\b`, `\f`, `\v`, `\0`, `\\`, the quotes, `\$`, `\xHH`, `\uHHHH`, `\u{H}` and a backslash at the end of a line). The old representer read every escape, so it merged `"\q"` and `"q"`, which stay apart here.

## Spellings that share a representation

JavaScript's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- Quote style: `'you'` → `"you"`, and `` `you` `` → `"you"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\u0041"` → `"A"`, `"\u{41}"` → `"A"`, and `'it\'s'` → `"it's"`.
- A backslash at the end of a line inside a string: `"a\` followed by `b"` on the next line → `"ab"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1.0` → `1` and `1e3` → `1000`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around an arrow function's single parameter: `(x) => x` → `x => x`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `{ a: 1, }` → `{ a: 1 }`, `f(a, b,)` → `f(a, b)`, and `function f(a, b,) {}` → `function f(a, b) {}`.
- A `;` at the end of a statement: `const n = 1` → `const n = 1;`, and `const n = 1;;` → `const n = 1;`.

## Analysis

The analysis replaces the old JavaScript analyzer (`exercism/javascript-analyzer`), for two-fer, gigasecond, resistor-color, resistor-color-duo, lasagna, annalyns-infiltration, elyses-analytic-enchantments and vehicle-purchase.
It gives the same comment keys and params.
Every solution that Rosetta sees passes its tests, so the analysis keeps only the comments that help such a solution.
These changes apply to every comment:

- The analysis gives no status. The old analyzer approved, disapproved or referred each solution, and the website no longer reads the status.
- The old analyzer stopped at the first of many checks, so a solution often got one comment where it needed several. Each check now runs on its own, unless this list says otherwise.
- An essential comment ends the analysis, and the essential comments of the old analyzer were about code that passes its tests. They are actionable.
- The old analyzer celebrated a solution that matched the exemplar (`general.exemplar`). The website gives that comment. So the 16 exercises that only had that comment, and freelancer-rates and poetry-club-door-policy, have no analysis.
- The old analyzer only gave many comments to a solution close to its one expected shape (such as a one-line two-fer with `'you'` as the default). Each comment now looks only for the code it talks about.

Each rule of the old analyzer, and what happened to it:

### Ported as it was

- `general.unexpected_splat_args` (two-fer).
- `gigasecond.signature_not_optimal`, `gigasecond.dont_use_date_parse`, `gigasecond.dont_use_date_value`, `gigasecond.prefer_side_effect_free_date` and `gigasecond.dont_use_get_seconds`.
- `resistor-color.signature_not_optimal`, `use_index_of`, `use_array_comprehensions`, `use_implicit_includes` and `dont_normalise_inputs`.
- `resistor-color-duo.signature_not_optimal`, `use_array_comprehensions`, `prefer_number_over_parse` and `use_math_instead_of_type_juggling`.
- `annalyns-infiltration.must_not_explicitly_cast` and `can_simplify_conditionals`.
- `elyses-analytic-enchantments.must_avoid_imperative_loop`, which still ends the analysis.
- `general.prefer_built_in_method` (elyses-analytic-enchantments), which still names only the first missing method and ends the analysis.
- `vehicle-purchase.unnecessary_if_statement`.

### Ported with a change

- `general.prefer_strict_equality` (two-fer) holds for `==` or `!=` anywhere in `twoFer`. The old analyzer only looked at an `if` on the parameter.
- `two-fer.optimise_default_value` holds if `twoFer` has one `if` or ternary and it tests the parameter. For a ternary, the old analyzer looked at its branches, and the analysis looks at its test, as for an `if`.
- `general.remove_stub_throw` (two-fer) holds for the stub's `throw` at the top level of `twoFer`, such as after its `return`. It is actionable, so the analysis carries on.
- `general.prefer_templated_strings` (two-fer) holds for `+` with a string anywhere in `twoFer`. The old analyzer only gave it to a one-line solution with `'you'` as the default.
- `two-fer.optimise_explicity_default_value` also holds for `name ?? 'you'`, which does the same as `name || 'you'`.
- `two-fer.export_inline` holds for any `export { }` list. The old analyzer only gave it to an approved solution.
- `general.prefer_const_over_let_and_var` (gigasecond) holds for any variable declared at the top of the file with `let` or `var`. In lasagna it holds for `EXPECTED_MINUTES_IN_OVEN`, as before.
- `gigasecond.prefer_number_comprehension` gives the number as written, such as `1000000000 * 1000`. For a top-level constant, the old analyzer gave the constant's name in its place.
- `general.replace_magic_with_identifier` (lasagna) holds for `40` in `remainingMinutesInOven` and `2` in `preparationTimeInMinutes`. The old analyzer also gave the `2` version when `preparationTimeInMinutes` had no `2` but had another shape than `layers * CONSTANT`.
- `lasagna.must_call_preparation_time_in_minutes` holds whenever `totalTimeInMinutes` doesn't call `preparationTimeInMinutes`. The old analyzer only reached it when the other two functions had their exact expected shapes.
- `annalyns-infiltration.must_not_use_literals` holds for `true` or `false` anywhere in the four functions. The old analyzer only looked at the first literal in each function.
- `resistor-color-duo.destructuring_in_parameter` holds if `decodedValue` uses `colors[0]` and `colors[1]` of a plain parameter, without `map` or `reduce`. The old analyzer only gave it to a solution of its expected shape.
- `vehicle-purchase.use_if_else` holds if the function's first `if` has no `else`, which is the early return its text describes. The old analyzer also gave it to a solution with no `if`, such as one with a ternary.
- `vehicle-purchase.avoid_duplicate_literal_usage` holds if `chooseVehicle` has " is clearly the better choice." more than once. The old analyzer meant to check that, but gave the comment to any `chooseVehicle` with two strings.

### Left out

- Comments that only fire on code that fails its tests: `general.no_method`, `no_named_export`, `no_parameter`, `no_value_returned`, `parse_error`, `error_captured_no_source`, `resistor-color-duo.limit_number_of_colors`, `must_declare_function` and `annalyns-infiltration.must_not_use_bitwise`.
- Comments that compare the solution with the exemplar or one expected shape: `general.exemplar`, `general.function_not_optimal`, `resistor-color-duo.must_optimise_helper`, `must_use_a_helper`, `must_add_missing_call` and `expected_different_call`.
- Comments that only explain a referral to a mentor: `general.unexpected_parameter` and `two-fer.redirect_incorrect_string_template`.
- Comments with a param that gives the source of a part of the solution, such as a function's signature. The analysis tree doesn't keep the source of each node, so these need a change to the engine: `gigasecond.export_inline`, `resistor-color.export_inline`, `resistor-color-duo.export_inline` (`method.signature`, `constant.signature`), `gigasecond.prefer_top_level_constant`, `gigasecond.prefer_extracted_top_level_constant` and `resistor-color-duo.prefer_extracted_top_level_constant` (`value`).
- The old analyzer defined `general.no_default_export`, `prefer_unprefixed_underscore_parameters`, `signature_changed` and `beta_disapprove_commentary_prefix`, but never gave them.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments and `import` lines by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the imports at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
