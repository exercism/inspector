# How Rosetta differs from the original D representer

D had no representer of its own, so the track used Basic. These are the D-specific changes from Basic:

- **Line breaks no longer make a difference.** For example, `bool f(int y) { return y > 1; }` on one line and the same function with its `{` on a line of its own used to get different representations, and now generate the same representation.
- **Rosetta renames every kind of name the solution defines.** Basic renamed none. Rosetta renames the module, functions, types, enum members, constants, aliases, template parameters, variables, parameters (including those of function literals), `foreach` variables, caught exceptions and labels. For example, `foreach (i; xs) { writeln(i); }` and `foreach (j; xs) { writeln(j); }` used to get different representations, and now generate the same representation. `writeln` keeps its name.
- **A function body after `=>` is the same as the body in braces with `return`.** For example, `int f(int x) => x * 2;` and `int f(int x) { return x * 2; }` used to get different representations, and now generate the same representation. D reads both as the same function.
- **Brackets around a function literal's single parameter make no difference.** For example, `xs.map!((x) => x * 2)` and `xs.map!(x => x * 2)` now generate the same representation. The brackets are optional around a single parameter.
- **Brackets around a single template argument make no difference.** For example, `s.to!int` and `s.to!(int)` now generate the same representation. D reads both as the same template argument.
- **Every D solution will get a new representation**, because D's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

D's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `` `a` `` → `"a"`, and `q{a < b}` → `"a < b"`.
- A raw string and the same string with escapes: `r"a\b"` → `"a\\b"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"A"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`. A number with a suffix, such as `10L` or `1.5f`, keeps its text, and so does a string with a suffix, such as `"a"d`.
- Brackets that only group: `(y % 4 == 0) && b` → `y % 4 == 0 && b`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `g(1, 2,)` → `g(1, 2)`, and `enum E { A, B, }` → `enum E { A, B }`.
- A `;` after a function: `int f() { return 1; };` → `int f() { return 1; }`.
- A body after `=>`: `int f() => 1;` → `int f() { return 1; }`.
- Brackets around a function literal's single parameter: `(x) => x * 2` → `x => x * 2`.
- Brackets around a single template argument: `to!int` → `to!(int)`.
