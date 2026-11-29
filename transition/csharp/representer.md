Rosetta replaces `exercism/csharp-representer` for C#.
[The README](../README.md#representer) lists the differences that apply to every language.

- Rosetta renames properties, enums, structs, interfaces, records, type parameters, local functions, `foreach` variables and `out var` variables. The old representer kept their names.
- `this.` before a name makes no difference, even when a parameter has the same name.

## Solutions that now share a representation

- The old representer only renamed classes, methods, parameters and variables declared with a type or `var`. Rosetta renames every name the solution defines, including properties, enums and their members, structs, interfaces, records, type parameters, local functions, `foreach` variables and `out var` variables.
  `public static T F<T>(T a) => a;` and `public static U F<U>(U a) => a;` were two representations. Now they're one. So were `foreach (var x in xs)` and `foreach (var n in xs)` with the same body, and `private int Count { get; set; }` and `private int Total { get; set; }`.
- `this.` before a name makes no difference, even when a parameter or local variable has the same name. Roslyn's simplifier kept it there. Rosetta gives the field and the parameter the same placeholder anyway, and two solutions only share a representation if both pass their tests.
  `this.count = count;` and `count = count;` in a constructor with the parameter `count` were two representations. Now they're one.

## Spellings that share a representation

C#'s parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- A verbatim string and its escaped spelling: `@"a""b"` → `"a\"b"`, and `@"a\n"` → `"a\\n"`.
- An escape in a string and the character it stands for: `"\x41"` → `"A"`, and `"A"` → `"A"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- The case of a `float` or `double` suffix: `1.5D` → `1.5d`, and `1E7F` → `10000000.0f`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Braces around the single statement of an `if` or `else`: `if (a > b) { return a; }` → `if (a > b) return a;`.
- A trailing comma after the last item: `new[] { 1, 2, }` → `new[] { 1, 2 }`, and `enum E { X, Y, }` → `enum E { X, Y }`.
- A `;` after a type's closing brace: `class A { };` → `class A { }`.

Rosetta also gives one representation to code that Roslyn reads differently but that works the same way: `this.` before a name (`this.count` → `count`), and the type's own name before one of its members (`Counter.Start()` → `Start()` inside `class Counter`).
