# Java's transition

This file says how the Java outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old Java representer (`exercism/java-representer`), which renamed the names in Spoon's model of the solution and printed the model back as formatted code.
It matches what the old representer did, apart from the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and these differences:

- A solution with a syntax error gets Basic's representation, which only drops comments and formatting. The old representer's compiler repaired small errors, such as a missing semicolon, and represented the result. Every solution that Rosetta sees passes its tests, so this only affects code that doesn't compile.
- A character literal keeps the text it is written with. The old representer read its value, so it merged `'A'` and `'A'`. No golden solution writes a character with a Unicode or octal escape.
- `else { if (a) b(); }` and `else if (a) b();` get the same representation, as they did before, but both are written as an `else` whose block holds the `if`. The old representer wrote both as an `else if`.

## Spellings that share a representation

Java's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- An escape and the character it stands for in a string: `"\101"` → `"A"`, `"\u0041"` → `"A"`, `"a\sb"` → `"a b"`, and `"it\'s"` → `"it's"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0`, `1.5e3F` → `1500.0f`, and `0x10l` → `16L`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a lambda's single parameter: `(x) -> x` → `x -> x`.
- Several variables in one declaration: `int a, b = 1;` → `int a; int b = 1;`.
- Braces around a single statement: `if (x) g();` → `if (x) { g(); }`, and the same for `else`, `for`, `while` and `do`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum C { RED, GREEN, }` → `enum C { RED, GREEN }`.
- A `;` after an enum's constants with nothing after it: `enum C { RED, GREEN; }` → `enum C { RED, GREEN }`.

## Analysis

The analysis replaces the old Java analyzer (`exercism/java-analyzer`), for annalyns-infiltration, hamming, lasagna, leap, log-levels, need-for-speed, salary-calculator, secrets, tim-from-marketing, two-fer, wizards-and-warriors and wizards-and-warriors-2.
It gives the same comment keys, params and types, apart from these differences.

- The analysis checks for a `main` method and for printing in these twelve exercises. The old analyzer checked for them in every exercise.
- The analysis gives no `exemplar` comment, because the website will celebrate exemplar solutions itself. It gives no `feedback_request` comment either.
- An essential comment ends the analysis, so it is the last comment. The old analyzer carried on and gave every comment.
- Hamming's `must_use_string_char_at_or_code_point_at` and `calculate_distance_in_constructor`, and log-levels' `use_substring_method_v2`, are left out. Each one asked for one design and flagged other correct solutions. Hamming's `constructor_too_long` and `method_too_long` are left out too, because the analysis's tree has no line numbers.
- Log-levels gives no `avoid_hard_coded_test_cases`. The old check flagged any method with two of "error", "warning" and "info" in its strings, which includes correct solutions that look for `"[ERROR]"`.
- Annalyns-infiltration's `some_parentheses_are_redundant` is left out, because the analysis's tree drops brackets that only group.
- Annalyns-infiltration's `avoid_comparison_with_literal` also covers `!=`, and leap's `no_built_in_methods` also covers a fully qualified name such as `java.time.Year`, without an import.
- Wizards-and-warriors-2 asks each `describe` with two or three parameters to call another `describe`. The old analyzer asked for an exact number of calls, and read the parameters' types from their names.
- `prefer_string_concatenation` looks for `String.format` and `formatted`. The old analyzer looked for any method with "format" in its name.
- `reuse_code` looks for a call to the method by its name. The old analyzer accepted any call with the method's name inside its own.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments, the package declaration and imports by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the package declaration and the imports at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
