# How Rosetta differs from the original JavaScript representer

These are the JavaScript-specific changes:

- **Export lists, such as `export { f }`, make no difference, and nor does a `module.exports` that only lists names.** The original representer kept both. For example, `function f() {}` followed by `export { f };` and `function f() {}` on its own used to get different representations, and now generate the same representation. So do `const f = () => 1;` followed by `module.exports = { f };` and `const f = () => 1;` on its own.
- **A declaration that only calls `require` makes no difference**, as an import doesn't. The original representer kept it. For example, `const fs = require("fs");` followed by `const x = 1;` and `const x = 1;` on its own now generate the same representation.
- **Exported functions, classes and variables get placeholders**, like every other name defined by the solution. The original representer kept the name of anything exported where it was declared. For example, `export const COLORS = ["black", "brown"];` and `export const COLOR_LIST = ["black", "brown"];` now generate the same representation.
- **Empty statements make no difference.** The original representer printed each one. The empty parts of a `for`, as in `for (;; i++)`, still count. For example, `const x = 1;;` and `const x = 1;` now generate the same representation.
- **A template string and a string with the same value are the same.** Rosetta reads the escapes in a template string. The original representer read the escapes in other strings, but printed a template's escapes as written. For example, `` const x = `a\nb`; `` and `const x = "a\nb";` now generate the same representation.
- **Library methods and properties keep their names.** The original representer gave a placeholder to every name apart from a short list, such as `toString`, `parseInt` and the `Math` functions. For example, `const f = (w) => w.toUpperCase();` and `const f = (w) => w.toLocaleUpperCase();` used to generate the same representation, and now get different ones. The library methods a solution calls are part of its approach, so a mentor may comment on them.
- **The keys of an object keep their names**, because a key is a property name and not a variable. The original representer gave each key a placeholder. For example, `const x = { a: 1 };` and `const x = { b: 1 };` used to generate the same representation, and now get different ones.
- **Rosetta reads only the common escapes**: `\n`, `\t`, `\r`, `\b`, `\f`, `\v`, `\0`, `\\`, the quotes, `\$`, `\xHH`, `\uHHHH`, `\u{H}` and a backslash at the end of a line. Any other escape keeps its spelling. The original representer read every escape. For example, `const x = "\q";` and `const x = "q";` used to generate the same representation, and now get different ones.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

JavaScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from number spelling and the template strings above.

- Quote style: `'you'` → `"you"`, and `` `you` `` → `"you"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\u0041"` → `"A"`, `"\u{41}"` → `"A"`, and `'it\'s'` → `"it's"`.
- A backslash at the end of a line inside a string: `"a\` followed by `b"` on the next line → `"ab"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1.0` → `1` and `1e3` → `1000`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around an arrow function's single parameter: `(x) => x` → `x => x`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `{ a: 1, }` → `{ a: 1 }`, `f(a, b,)` → `f(a, b)`, and `function f(a, b,) {}` → `function f(a, b) {}`.
- A `;` at the end of a statement: `const n = 1` → `const n = 1;`, and `const n = 1;;` → `const n = 1;`.
