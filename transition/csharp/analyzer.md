# How Rosetta differs from the original C# analyzer

Rosetta analyses the four exercises that had comments (gigasecond, leap, two-fer and weighing-machine), with the same comment keys, params and types.
The original analyzer's tree had type information. Rosetta reads only the code, so some rules match by name.

## Other exercises

### Changes

Every other exercise gets the general checks, as it did with the original analyzer. For example, a lasagna solution that calls `Console.WriteLine` gets `csharp.general.do_not_write_to_console`. The changes to the general comments below apply to these exercises too.

## General comments in every exercise

### Changes

`csharp.general.use_string_interpolation_not_string_concatenation` fires on a `+` if Rosetta can tell that both sides are strings.
Rosetta has no type checker, so it reads the types from the code. A side counts as a string if it is a string literal, a name declared `string` in the solution, a `var` set to a string, a call to a method in the solution declared to return `string`, a call to `ToString()`, or another `+` with a string on one side.
The original analyzer knew every type, so it also gave the comment for strings from the standard library. For example, `"Failed: " + exception.Message` used to get this comment, and now gets no comment.

### Fixes

There is one new comment:

- `csharp.general.use_null_coalescing_operator_not_null_check` fires on a ternary that checks a value against `null` and gives the value back. The original analyzer's check never matched any code. For example, `name == null ? "you" : name` used to get no comment, and now gets this one.

The following comment now fires on more solutions:

- `csharp.general.use_string_interpolation_not_string_format` fires on any `string.Format` call. The original analyzer only gave it for the overload with one value. For example, `string.Format("One for {0}, one for {1}.", name, "me")` used to get no comment, and now gets this one.

The following comment now fires on fewer solutions:

- `csharp.general.property_better_use_initializer` fires if a constructor sets a property to a value that uses none of the constructor's parameters, because its text is about default values. The original analyzer also gave it for a value that uses a parameter. For example, `Name = name.Trim();` in a constructor used to get this comment, and now gets no comment.

## Gigasecond

### Changes

`csharp.gigasecond.use_1e9_not_math_pow` fires on `Math.Pow(10, 9)`, and its `value` is always that code. For example, `moment.AddSeconds(Math.Pow(10, 9))` now gets it with `value: "Math.Pow(10, 9)"`.

### Fixes

`csharp.gigasecond.use_add_seconds` now fires once. The original analyzer gave it twice to a solution that called `AddDays`, such as `moment.AddDays(1000000000.0 / 86400)`.

## Leap

Leap has no changes of its own. The general comments above apply to it.

## Two-fer

### Changes

There is one comment that students no longer get:

- `csharp.two-fer.use_default_value` is gone. It only held for a passing solution that also overloads `Speak`, which already gets `csharp.two-fer.use_default_value_not_overloads`.

### Fixes

The following comment now fires on more solutions:

- `csharp.two-fer.use_string_interpolation_not_string_concat` fires on `string.Concat` with any number of arguments. The original analyzer only gave it for three. For example, `string.Concat("One for ", name, ", one for me", ".")` used to get no comment, and now gets this one.

The following comment now fires on fewer solutions:

- `csharp.two-fer.invalid_default_value` no longer fires on a default of `null`, because `name = null` with `??` is a good solution. The original analyzer gave it for any default other than `"you"`. For example, `Speak(string name = null) => $"One for {name ?? "you"}, one for me."` used to get this comment, and now gets no comment.

## Weighing-machine

### Changes

There is one comment that students no longer get:

- `csharp.weighing-machine.use_math_round_in_display_weight` is gone. It asked for one way of rounding, and ended the analysis for a solution that rounds correctly with a format string.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
