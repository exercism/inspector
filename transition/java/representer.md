Rosetta replaces `exercism/java-representer` for Java.
[The README](../README.md#representer) lists the differences that apply to every language.

- A solution with a syntax error, such as a missing semicolon, now gets Basic's representation.
- A character literal keeps the escape it is written with.

## Solutions that no longer share a representation

- A solution with a syntax error gets Basic's representation. The old representer's compiler repaired small errors, such as a missing semicolon, and represented the result. Every solution that Rosetta sees passes its tests, so this only affects code that doesn't compile.
  `class A { int x = 1 }` and `class A { int x = 1; }` were one representation. Now they're two.
- A character literal keeps the text it is written with. The old representer read its value. No golden solution writes a character with a Unicode or octal escape.
  `char c = '\u0041';` and `char c = 'A';` were one representation. Now they're two.

## Other changes

- An `if` inside an `else` block and an `else if` still share a representation, but Rosetta writes both as an `else` whose block holds the `if`. The old representer wrote both as an `else if`.
  `else { if (a) b(); }` and `else if (a) b();` get one representation, as before.

## Spellings that share a representation

Java's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- An escape and the character it stands for in a string: `"\101"` → `"A"`, `"\u0041"` → `"A"`, `"a\sb"` → `"a b"` and `"it\'s"` → `"it's"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0`, `1.5e3F` → `1500.0f` and `0x10l` → `16L`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a lambda's single parameter: `(x) -> x` → `x -> x`.
- Several variables in one declaration: `int a, b = 1;` → `int a; int b = 1;`.
- Braces around a single statement: `if (x) g();` → `if (x) { g(); }`, and the same for `else`, `for`, `while` and `do`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum C { RED, GREEN, }` → `enum C { RED, GREEN }`.
- A `;` after an enum's constants with nothing after it: `enum C { RED, GREEN; }` → `enum C { RED, GREEN }`.
