Rosetta replaces `exercism/javascript-representer` for JavaScript.
[The README](../README.md#representer) lists the differences that apply to every language.

- Library methods and properties keep their names, so `s.toUpperCase()` and `s.toLocaleUpperCase()` are now two representations.
- The keys of an object keep their names, so `{ a: 1 }` and `{ b: 1 }` are now two representations.
- Exported functions, classes and variables get placeholders, like every other name defined by the solution.
- Export lists, `module.exports = { ... }` and `require` declarations make no difference.
- A template string and a string with the same value share a representation.
- Rosetta reads only the common escapes, so `"\q"` and `"q"` are now two representations.

## Solutions that now share a representation

- Export lists such as `export { f }` make no difference, and nor does a `module.exports` that only lists names. The old representer kept both.
  `function f() {}` followed by `export { f };` and `function f() {}` on its own were two representations. Now they're one.
  `const f = () => 1;` followed by `module.exports = { f };` and `const f = () => 1;` on its own were two representations. Now they're one.
- A declaration that only calls `require` makes no difference, as an import doesn't. The old representer kept it.
  `const fs = require("fs");` followed by `const x = 1;` and `const x = 1;` on its own were two representations. Now they're one.
- The names of exported functions, classes and variables make no difference. The old representer kept the name of anything exported where it was declared.
  `export const COLORS = ["black", "brown"];` and `export const COLOR_LIST = ["black", "brown"];` were two representations. Now they're one.
- Empty statements make no difference. The old representer printed each one. The empty parts of a `for`, as in `for (;; i++)`, still count.
  `const x = 1;;` and `const x = 1;` were two representations. Now they're one.
- Rosetta reads the escapes in a template string. The old representer read the escapes in other strings, but printed a template's escapes as written.
  `` const x = `a\nb`; `` and `const x = "a\nb";` were two representations. Now they're one.

## Solutions that no longer share a representation

- The names of methods and properties defined elsewhere, such as the library's string and array methods, keep their names. The old representer gave a placeholder to every name apart from a short list, such as `toString`, `parseInt` and the `Math` functions.
  `const f = (w) => w.toUpperCase();` and `const f = (w) => w.toLocaleUpperCase();` were one representation. Now they're two.
- The keys of an object keep their names, because a key is a property name and not a variable. The old representer gave each key a placeholder.
  `const x = { a: 1 };` and `const x = { b: 1 };` were one representation. Now they're two.
- Rosetta reads only the common escapes: `\n`, `\t`, `\r`, `\b`, `\f`, `\v`, `\0`, `\\`, the quotes, `\$`, `\xHH`, `\uHHHH`, `\u{H}` and a backslash at the end of a line. Any other escape keeps its spelling. The old representer read every escape.
  `const x = "\q";` and `const x = "q";` were one representation. Now they're two.

## Spellings that share a representation

JavaScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from number spelling and the template strings above.

- Quote style: `'you'` → `"you"`, and `` `you` `` → `"you"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\u0041"` → `"A"`, `"\u{41}"` → `"A"`, and `'it\'s'` → `"it's"`.
- A backslash at the end of a line inside a string: `"a\` followed by `b"` on the next line → `"ab"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1.0` → `1` and `1e3` → `1000`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around an arrow function's single parameter: `(x) => x` → `x => x`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `{ a: 1, }` → `{ a: 1 }`, `f(a, b,)` → `f(a, b)`, and `function f(a, b,) {}` → `function f(a, b) {}`.
- A `;` at the end of a statement: `const n = 1` → `const n = 1;`, and `const n = 1;;` → `const n = 1;`.
