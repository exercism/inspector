# C#'s transition

This file says how the C# outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old C# representer (`exercism/csharp-representer`), which ran Roslyn's simplifier and then its own rewriters.
It matches what the old representer did, apart from the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and this difference:

- `this.` is dropped before every name, even when a parameter or local variable has the same name, as in `this.count = count`. Roslyn's simplifier kept it there. The engine renames by name, so the field and the parameter get the same placeholder anyway, and two solutions only merge if both pass their tests.

## Spellings that share a representation

C#'s parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- A verbatim string and its escaped spelling: `@"a""b"` → `"a\"b"`, and `@"a\n"` → `"a\\n"`.
- An escape in a string and the character it stands for: `"\x41"` → `"A"`, and `"\u0041"` → `"A"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- The case of a `float` or `double` suffix: `1.5D` → `1.5d`, and `1E7F` → `10000000.0f`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Braces around the single statement of an `if` or `else`: `if (a > b) { return a; }` → `if (a > b) return a;`.
- A trailing comma after the last item: `new[] { 1, 2, }` → `new[] { 1, 2 }`, and `enum E { X, Y, }` → `enum E { X, Y }`.
- A `;` after a type's closing brace: `class A { };` → `class A { }`.

Rosetta also gives the same representation to code that Roslyn reads differently but that works the same way: `this.` before a name (`this.count` → `count`), and the type's own name before one of its members (`Counter.Start()` → `Start()` inside `class Counter`).

## Analysis

The analysis replaces the old C# analyzer (`exercism/csharp-analyzer`), for the four exercises that had comments: gigasecond, leap, two-fer and weighing-machine.
The old analyzer ran its general checks on every exercise. This analysis turns them on for those four exercises, and another exercise gets them once it has an analysis of its own.
It gives the same comment keys, params and types. The old analyzer's tree had type information, and this analysis reads only the code, so some rules match by name.

These rules work as they did:

- `csharp.general.use_expression_bodied_member`, `has_main_method`, `do_not_assign_and_return` and `do_not_write_to_console`.
- Weighing-machine's `csharp.general.property_is_not_auto_property`, `property_use_getter_only` and `use_private_visibility`.
- Gigasecond's `do_not_create_datetime` and `use_1e9_or_digit_separator`.
- Leap's `do_not_use_is_leap_year`, `do_not_use_if_statement` and `use_minimum_number_of_checks`.
- Two-fer's `use_default_value_not_overloads`, `use_null_coalescing_operator_not_is_null_or_empty` and `use_null_coalescing_operator_not_is_null_or_white_space`.

These rules work differently:

- `csharp.general.use_string_interpolation_not_string_format` holds for any `string.Format` call. The old analyzer only gave it for the overload with one value.
- `csharp.general.use_string_interpolation_not_string_concatenation` holds for a `+` with a string literal on either side. The old analyzer knew the types, so it also gave it for `a + b` with two string variables.
- `csharp.general.use_null_coalescing_operator_not_null_check` holds for a ternary that checks a value against `null` and gives the value back, such as `name == null ? "you" : name`. The old analyzer's check never matched any code.
- `csharp.general.property_better_use_initializer` holds if a constructor sets a property to a value that uses none of the constructor's parameters, as its text is about default values. The old analyzer also gave it for `Name = name.Trim()`.
- Gigasecond's `use_add_seconds` is given once. The old analyzer gave it twice to a solution that called `AddDays`.
- Gigasecond's `use_1e9_not_math_pow` holds for `Math.Pow(10, 9)`, and its `value` is always that code.
- Two-fer's `invalid_default_value` isn't given for a default of `null`, because `name = null` with `??` is a good solution. The old analyzer gave it for any default other than `"you"`.
- Two-fer's `use_string_interpolation_not_string_concat` holds for `string.Concat` with any number of arguments. The old analyzer only gave it for three.

These rules are left out:

- Weighing-machine's `use_math_round_in_display_weight` asked for one way of rounding, and ended the analysis for a solution that rounds correctly with a format string.
- Two-fer's `use_default_value` only held for a passing solution that also overloads `Speak`, which already gets `use_default_value_not_overloads`.
- The old analyzer declared `csharp.general.do_not_use_nested_if_statement`, `convert_field_to_const` and `convert_variable_to_const`, and two-fer's `use_single_formatted_string_not_multiple`, `use_string_interpolation_not_string_replace` and `use_string_interpolation_not_string_join`, but never gave them.
- The old analyzer's `missing_class`, `missing_method`, `invalid_method_signature`, `missing_property`, `property_setter_is_not_private`, `has_compile_errors` and `remove_throw_not_implemented_exception` were never given, and most of them only apply to code that fails its tests.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments and `using` lines by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the `using` directives at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
