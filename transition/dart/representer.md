Rosetta replaces Basic for Dart. Dart had no representer of its own, so the track used Basic.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks no longer make a difference.
- Rosetta renames every name the solution defines, and Basic renamed none.
- Strings and numbers are read as their values, so `'you'` and `"you"`, and `0x1F` and `31`, are the same.
- `export` directives make no difference, as imports make none.
- Every Dart solution will get a new representation.

## Solutions that now share a representation

- Line breaks make no difference. Basic kept them.
  `bool f(int y) { return y > 1; }` on one line and the same function with its `{` on a line of its own were two representations. Now they're one.
- `export` directives make no difference, as imports make none. Basic dropped only the imports.
  `export 'src/a.dart';` followed by `int x = 1;` and `int x = 1;` on its own were two representations. Now they're one.
- Braces around a name in a string make no difference.
  `'Hi $name'` and `'Hi ${name}'` were two representations. Now they're one.

## Other changes

- Every Dart solution will get a new representation, because Dart's version goes from Basic's 5 to 6.

## Spellings that share a representation

Dart's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- Quote style: `'you'` → `"you"`, and `'''you'''` → `'you'`.
- A raw string and its escaped spelling: `r'a\n'` → `'a\\n'`.
- An escape and the character it stands for: `'\x41'` → `'A'`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `010` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `f(a, b,)` → `f(a, b)`.
- Braces around a name in a string: `'$name'` → `'${name}'`.
