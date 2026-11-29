# How Rosetta differs from the original CFML representer

CFML had no representer of its own, so it used Basic, the token-based representation.
These are the CFML-specific changes from Basic:

- **The names defined by the solution no longer matter, including the variables set on the `this`, `variables` and `local` scopes.** This covers functions, parameters, local variables, and the variables of `for ... in` loops, closures and `catch`. Built-in functions, named arguments, attributes and types keep their names. For example, `variables.total = 1` and `variables.sum = 1`, in functions with different names, used to get different representations, and now generate the same representation.
- **The case of names, keywords and operators no longer matters.** CFML ignores it, so Rosetta does too. Strings keep their case, and the mapping gives each renamed name in lower case. For example, `return ArrayLen(Values);` and `return arraylen(values);` now generate the same representation.
- **Line breaks and indentation no longer matter.** For example, a function written over three lines and the same function written on one line now generate the same representation.
- **A `;` after the last statement, and an empty statement, no longer matter.** For example, `return a }` and `return a; }` now generate the same representation. CFML reads the code the same with or without them.
- **Each word operator and its symbol are the same.** For example, `return a EQ b AND NOT a;` and `return a == b && !a;` now generate the same representation. `===` and `==` stay apart. Each word is another spelling of the same operator.
- **`=` and `:` in a struct are the same.** For example, `return {a = 1};` and `return {a: 1};` now generate the same representation. A quoted key stays apart from an unquoted one. CFML builds the same struct either way.
- **`elseif` and `else if` are the same.** For example, `} elseif (a) {` and `} else if (a) {` now generate the same representation. CFML reads both as the same branch.
- **Brackets around a lone arrow function parameter no longer matter.** For example, `xs.map(x => x)` and `xs.map((x) => x)` now generate the same representation. The brackets are optional around a single parameter.
- **The `#` around an expression outside a string no longer matters.** For example, `return #a#;` and `return a;` now generate the same representation. Outside a string, the `#` changes nothing.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

A CFML engine's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- The case of names and keywords: `PUBLIC FUNCTION f()` → `public function f()`, and `ArrayLen(a)` → `arraylen(a)`.
- Quote style: `'you'` → `"you"`.
- A doubled quote or `#` in a string and the character it stands for: `'it''s'` → `"it's"`, and `"a##b"` → the string `a#b`.
- The `#` around an expression outside a string: `return #a#;` → `return a;`.
- A `;` after the last statement: `return a` → `return a;`.
- An empty statement: `a = 1; ; return a;` → `a = 1; return a;`.
- Brackets that only group, including around a whole `return` expression: `return (a + b);` → `return a + b;`, and `(a * b) + 1` → `a * b + 1`.
- Word operators and their symbols, in any case: `a AND b` → `a && b`, `a OR b` → `a || b`, `NOT a` → `!a`, `a MOD b` → `a % b`, `a EQ b` and `a IS b` → `a == b`, `a NEQ b`, `a IS NOT b` and `a <> b` → `a != b`, `a LT b` and `a LESS THAN b` → `a < b`, `a LTE b` and `a LE b` → `a <= b`, `a GT b` and `a GREATER THAN b` → `a > b`, `a GTE b` → `a >= b`, and `a CT b` → `a CONTAINS b`.
- `elseif` and `else if`: `} elseif (b) {` → `} else if (b) {`.
- Brackets around a lone arrow function parameter: `x => x` → `(x) => x`.
- `=` and `:` in a struct literal: `{a = 1, "b" = 2}` → `{a: 1, "b": 2}`.
- Number syntax: `010` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`.
