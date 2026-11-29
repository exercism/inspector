# How Rosetta differs from the original Java representer

These are the Java-specific changes:

- **A solution with a syntax error, such as a missing semicolon, now gets Basic's representation.** The original representer's compiler repaired small errors and represented the result. Every solution that Rosetta sees passes its tests, so this only affects code that doesn't compile. For example, `class A { int x = 1 }` and `class A { int x = 1; }` used to generate the same representation, and now get different ones.
- **A character literal keeps the escape it is written with.** The original representer read its value. No golden solution writes a character with a Unicode or octal escape. For example, `char c = 'A';` and `char c = 'A';` used to generate the same representation, and now get different ones.
- **An `if` inside an `else` block and an `else if` still generate the same representation, but Rosetta writes both as an `else` whose block holds the `if`.** The original representer wrote both as an `else if`. For example, `else { if (a) b(); }` and `else if (a) b();` get one representation, as before.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Java's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- An escape and the character it stands for in a string: `"\101"` → `"A"`, `"\u0041"` → `"A"`, `"a\sb"` → `"a b"` and `"it\'s"` → `"it's"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0`, `1.5e3F` → `1500.0f` and `0x10l` → `16L`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a lambda's single parameter: `(x) -> x` → `x -> x`.
- Several variables in one declaration: `int a, b = 1;` → `int a; int b = 1;`.
- Braces around a single statement: `if (x) g();` → `if (x) { g(); }`, and the same for `else`, `for`, `while` and `do`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum C { RED, GREEN, }` → `enum C { RED, GREEN }`.
- A `;` after an enum's constants with nothing after it: `enum C { RED, GREEN; }` → `enum C { RED, GREEN }`.
