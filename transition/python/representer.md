# How Rosetta differs from the original Python representer

These are the Python-specific changes:

- **`elif` and an `else` that holds only an `if` are now different.** Python's parser gives them the same tree, so the original representer gave them one representation. A mentor would tell a student who writes the second to use `elif`. For example, `elif a > 2:` and `else:` followed by an indented `if a > 2:` used to generate the same representation, and now don't.
- **The name given with `as` in an import keeps its name.** Rosetta drops every import, so the solution never defines the alias. The original representer kept imports and renamed the alias. For example, `import numpy as np` with `np.sum(a)`, and `import numpy as n` with `n.sum(a)`, used to generate the same representation, and now don't. Most solutions use the usual alias, such as `np`, so a split like this only means a mentor sees one more solution.
- **`from __future__` imports still count, although Rosetta drops every other import**, because they change how Python reads the file. For example, `from __future__ import annotations` above a function still gives a different representation from the function on its own.
- **`self` and Python's built-in names are renamed when the solution defines them.** The original representer kept names such as `self`, `sum`, `list` and `next`. For example, `def f(list): return list` and `def f(xs): return xs` now generate the same representation, and so do a method that uses `self` and the same method that uses `this`.
- **Rare escapes stay as written.** We only read `\n`, `\t`, `\r`, `\a`, `\b`, `\f`, `\v`, `\\`, `\'`, `\"` and a backslash before a line break. The original representer read every escape. For example, `return "\x41"` and `return "A"` used to generate the same representation, and now don't.
- **A decimal keeps every digit.** Python rounds a float to 17 significant figures, so the original representer gave `77555998125.445779` and `77555998125.44579` one representation. Now they're different.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Python's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer did the same.

- Quote style: `'you'` → `"you"`, and `'''you'''` → `'you'`.
- A raw string and the same string with escapes: `r"a\n"` → `"a\\n"`.
- An escape and the character it stands for: `'a\'b'` → `"a'b"`.
- The case of a string's prefix: `B"a"` → `b"a"`, and `F"{b}"` → `f"{b}"`.
- Strings written next to each other: `"a" "b"` → `"ab"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0`, `2j` → `2.0j` and `1.5J` → `1.5j`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a tuple: `a, b = x` → `(a, b) = x`, and `return a, b` → `return (a, b)`.
- Brackets around a generator that is a call's only argument: `sum((x for x in xs))` → `sum(x for x in xs)`.
- A list pattern and a tuple pattern in a `case`: `case [a, b]:` → `case (a, b):`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `f(a, b,)` → `f(a, b)`.
- A `;` at the end of a statement: `x = 1;` → `x = 1`.
- A backslash that continues a line: `1 + \` and `2` on the next line → `1 + 2`.
