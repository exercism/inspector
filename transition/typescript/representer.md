# How Rosetta differs from the original TypeScript representer

These are the TypeScript-specific changes:

- **A string is its value.** The original representer printed each string's source text as well as its value, so it kept different syntactic sugar apart. For example, `const x = 'a';`, `const x = "a";` and ``const x = `a`;`` used to get different representations, and now generate the same representation. So do `const x = "\x41";` and `const x = "A";`.
- **A number is its value.** JavaScript has one number type, so `1_000`, `1000.0`, `1e3` and `0x3E8` are the same number. The original representer printed each number's source text too. For example, `const x = 1_000;` and `const x = 0x3E8;` used to get different representations, and now generate the same representation.
- **Empty statements make no difference.** The original representer kept each one. The empty parts of a `for`, as in `for (;; i++)`, still count. For example, `const x = 1;;` and `const x = 1;` now generate the same representation.
- **A private name such as `#count` gets a placeholder**, because the solution defines it. The original representer kept it. For example, `class A { #count = 0; f() { return this.#count; } }` and `class A { #n = 0; f() { return this.#n; } }` now generate the same representation.
- **Export lists, such as `export { f }`, make no difference, and nor do a `module.exports` that only lists names and a declaration that only calls `require`.** The original representer kept all three. For example, `function f(): void {}` followed by `export { f };` and `function f(): void {}` on its own used to get different representations, and now generate the same representation. So do `const fs = require("fs");` followed by `const x = 1;` and `const x = 1;` on its own.
- **Library methods, properties and types keep their names.** The original representer gave a placeholder to every name. For example, `Math.max(a, b)` and `Math.min(a, b)` used to generate the same representation, and now get different ones, and so do `xs: Array<number>` and `xs: Set<number>`. The library methods and types a solution uses are part of its approach, so a mentor may comment on them.
- **The keys of an object keep their names**, because a key is a property name and not a variable. The original representer gave each key a placeholder. For example, `const x = { a: 1 };` and `const x = { b: 1 };` used to generate the same representation, and now get different ones.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

TypeScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from quote style, escapes, number syntax and empty statements.

- Quote style: `'you'` → `"you"`, and `` `you` `` → `"you"`.
- An escape in a string and the character it stands for: `"\x41"` → `"A"`, `"\u{41}"` → `"A"`, `'it\'s'` → `"it's"`, and `"a\nb"` → a template with a real line break.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o10` → `8`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000` and `1.0` → `1`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around an arrow function's single untyped parameter: `(x) => x + 1` → `x => x + 1`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, `g(a, b,)` → `g(a, b)`, `{ a: 1, }` → `{ a: 1 }`, and `f(a: number,)` → `f(a: number)`.
- A `;` after a statement, and an empty statement: `return 1;` → `return 1`, and `let a = 1;;` → `let a = 1;`.
- The separator between an interface's members: `{ a: number; b: string; }` → `{ a: number, b: string }`.
