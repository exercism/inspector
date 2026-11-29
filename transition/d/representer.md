Rosetta replaces Basic for D. D had no representer of its own, so the track used Basic.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks no longer make a difference.
- Rosetta renames every name the solution defines, and Basic renamed none.
- Strings and numbers are read as their values, so `` `a` `` and `"a"`, and `0x1F` and `31`, are the same.
- `=> x` and `{ return x; }` share a representation, and so do other spellings that D reads as the same.
- Every D solution will get a new representation.

## Solutions that now share a representation

- Line breaks make no difference. Basic kept them.
  `bool f(int y) { return y > 1; }` on one line and the same function with its `{` on a line of its own were two representations. Now they're one.
- Rosetta renames every kind of name the solution defines: its module, functions, types, enum members, constants, aliases, template parameters, variables, parameters (including those of function literals), `foreach` variables, caught exceptions and labels.
  `foreach (i; xs) { writeln(i); }` and `foreach (j; xs) { writeln(j); }` were two representations. Now they're one, and `writeln` keeps its name.
- A function body after `=>` shares a representation with the same body in braces with `return`.
  `int f(int x) => x * 2;` and `int f(int x) { return x * 2; }` were two representations. Now they're one.
- Brackets around a function literal's single parameter make no difference.
  `xs.map!((x) => x * 2)` and `xs.map!(x => x * 2)` were two representations. Now they're one.
- Brackets around a single template argument make no difference.
  `s.to!int` and `s.to!(int)` were two representations. Now they're one.

## Other changes

- Every D solution will get a new representation, because D's version goes from Basic's 5 to 6.

## Spellings that share a representation

D's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `` `a` `` → `"a"`, and `q{a < b}` → `"a < b"`.
- A raw string and its escaped spelling: `r"a\b"` → `"a\\b"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"A"` → `"A"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`. A number with a suffix, such as `10L` or `1.5f`, keeps its text, and so does a string with a suffix, such as `"a"d`.
- Brackets that only group: `(y % 4 == 0) && b` → `y % 4 == 0 && b`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `g(1, 2,)` → `g(1, 2)`, and `enum E { A, B, }` → `enum E { A, B }`.
- A `;` after a function: `int f() { return 1; };` → `int f() { return 1; }`.
- A body after `=>`: `int f() => 1;` → `int f() { return 1; }`.
- Brackets around a function literal's single parameter: `(x) => x * 2` → `x => x * 2`.
- Brackets around a single template argument: `to!int` → `to!(int)`.
