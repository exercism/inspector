Rosetta replaces `exercism/csharp-analyzer` for C#.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses the four exercises that had comments (gigasecond, leap, two-fer and weighing-machine), with the same comment keys, params and types.
The old analyzer's tree had type information, and Rosetta reads only the code, so some rules match by name.

- The general checks, such as `csharp.general.do_not_write_to_console`, now run only on those four exercises.
- Concatenating two string variables no longer gets a comment, because Rosetta can't see their types.
- A ternary such as `name == null ? "you" : name` now gets `use_null_coalescing_operator_not_null_check`.
- Two-fer no longer comments on a default of `null`, and weighing-machine no longer asks for `Math.Round`.
- Some rules match more code, such as any `string.Format` call or `string.Concat` with any number of arguments.

## Comments students no longer get

- The old analyzer ran its general checks on every exercise. Rosetta runs them on the four exercises above, and another exercise gets them once it has an analysis of its own.
  A lasagna solution that calls `Console.WriteLine` got `csharp.general.do_not_write_to_console`. Now it gets no comment.
- Weighing-machine's `use_math_round_in_display_weight` is left out. It asked for one way of rounding, and ended the analysis for a solution that rounds correctly with a format string.
- Two-fer's `use_default_value` is left out. It only held for a passing solution that also overloads `Speak`, which already gets `use_default_value_not_overloads`.
- Two-fer's `invalid_default_value` isn't given for a default of `null`, because `name = null` with `??` is a good solution. The old analyzer gave it for any default other than `"you"`.
  `Speak(string name = null) => $"One for {name ?? "you"}, one for me."` got `csharp.two-fer.invalid_default_value`. Now it gets no comment.

## Comments that fire differently

- `csharp.general.use_string_interpolation_not_string_format` is given for any `string.Format` call. The old analyzer only gave it for the overload with one value.
  `string.Format("One for {0}, one for {1}.", name, "me")` got no comment. Now it gets `use_string_interpolation_not_string_format`.
- `csharp.general.use_string_interpolation_not_string_concatenation` is given for a `+` with a string literal on either side. The old analyzer knew the types, so it also gave it for `a + b` with two string variables.
  `a + b`, with `a` and `b` strings, got `use_string_interpolation_not_string_concatenation`. Now it gets no comment.
- `csharp.general.property_better_use_initializer` is given if a constructor sets a property to a value that uses none of the constructor's parameters, as its text is about default values. The old analyzer also gave it for a value that uses a parameter.
  `Name = name.Trim();` in a constructor got `property_better_use_initializer`. Now it gets no comment.
- Gigasecond's `use_add_seconds` is given once. The old analyzer gave it twice to a solution that called `AddDays`.
  `moment.AddDays(1000000000.0 / 86400)` got `csharp.gigasecond.use_add_seconds` twice. Now it gets it once.
- Gigasecond's `use_1e9_not_math_pow` is given for `Math.Pow(10, 9)`, and its `value` is always that code.
  `moment.AddSeconds(Math.Pow(10, 9))` now gets `use_1e9_not_math_pow` with `value: "Math.Pow(10, 9)"`.
- Two-fer's `use_string_interpolation_not_string_concat` is given for `string.Concat` with any number of arguments. The old analyzer only gave it for three.
  `string.Concat("One for ", name, ", one for me", ".")` got no comment. Now it gets `csharp.two-fer.use_string_interpolation_not_string_concat`.

## Comments students now get that they didn't before

- `csharp.general.use_null_coalescing_operator_not_null_check` is given for a ternary that checks a value against `null` and gives the value back. The old analyzer's check never matched any code.
  `name == null ? "you" : name` got no comment. Now it gets `use_null_coalescing_operator_not_null_check`.
