Rosetta replaces Basic, the token-based representation that CFML used before, because CFML had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The case of names, keywords and operators makes no difference.
- Line breaks, indentation, a final `;` and empty statements make no difference.
- Each word operator, such as `EQ` or `AND`, shares a representation with its symbol.
- `{a = 1}` and `{a: 1}`, `elseif` and `else if`, and `#a#` and `a` share a representation.
- Rosetta renames the variables set on the `this`, `variables` and `local` scopes.

## Solutions that now share a representation

- The names of variables set on the `this`, `variables` and `local` scopes make no difference, as with functions, parameters, local variables, and the variables of `for ... in` loops, closures and `catch`. Built-in functions, named arguments, attributes and types keep their names.
  `variables.total = 1` and `variables.sum = 1`, in functions with different names, were two representations. Now they're one.
- CFML ignores the case of names, keywords and operators, so the case makes no difference. Strings keep their case, and the mapping gives each renamed name in lower case.
  `return ArrayLen(Values);` and `return arraylen(values);` were two representations. Now they're one.
- Line breaks and indentation make no difference.
  A function written over three lines and the same function written on one line were two representations. Now they're one.
- A `;` after the last statement, and an empty statement, make no difference.
  `return a }` and `return a; }` were two representations. Now they're one.
- Each word operator shares a representation with its symbol. `===` and `==` stay apart.
  `return a EQ b AND NOT a;` and `return a == b && !a;` were two representations. Now they're one.
- `=` and `:` in a struct make no difference. A quoted key stays apart from an unquoted one.
  `return {a = 1};` and `return {a: 1};` were two representations. Now they're one.
- `elseif` and `else if` make no difference.
  `} elseif (a) {` and `} else if (a) {` were two representations. Now they're one.
- Brackets around a lone arrow function parameter make no difference.
  `xs.map(x => x)` and `xs.map((x) => x)` were two representations. Now they're one.
- The `#` around an expression outside a string makes no difference.
  `return #a#;` and `return a;` were two representations. Now they're one.

## Spellings that share a representation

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
- Number spelling: `010` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`.
