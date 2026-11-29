# How Rosetta differs from the original Pyret representer

Pyret had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the Pyret-specific changes:

- **The names chosen by the student no longer matter.** Rosetta renames functions, parameters, the names bound by `=`, `var`, `rec`, `for`, `cases` and tuple bindings, data types and their variants and fields, type parameters, type aliases, the keys of objects and methods, and the columns of tables. Names from Pyret's libraries, such as `num-modulo`, `map` and the keys of a `reactor`, keep their names. For example, `fun leap(year): num-modulo(year, 4) == 0 end` and `fun is-leap(y): num-modulo(y, 4) == 0 end` used to get different representations, and now generate the same representation.
- **`use context`, `provide`, `provide-types`, `include` and `import` no longer matter.** A name given by `import lists as L` keeps its name, so `L.map` stays as written. For example, `use context essentials2020` and `provide: leap end` above `fun leap(year): year end` now generate the same representation as `fun leap(year): year end` on its own.
- **Line breaks, a trailing `,` or `;`, and the `|` before the first variant no longer matter.** For example, `fun f(x): x end` on one line and over three lines now generate the same representation, and so do `[list: 1, 2,]` and `[list: 1, 2]`, and `data D: | a | b end` and `data D: a | b end`.
- **Brackets around a chain of one operator no longer matter**, because Pyret reads the chain from the left. For example, `(a + b) + c` and `a + b + c` now generate the same representation, and `a + (b + c)` is still different.
- **A lambda in braces is the same as `lam`.** For example, `xs.map({(x): x * 2})` and `xs.map(lam(x): x * 2 end)` now generate the same representation.
- **Strings written in different ways are the same.** Rosetta reads the `\n`, `\t`, `\r`, `\\`, `\"`, `\'` and `` \` `` escapes, and strips the blanks at the ends of a string in triple backticks, as Pyret does. Any other escape keeps its spelling. For example, `'a"b'` and `"a\"b"` now generate the same representation, and so do ```` ```  a  ``` ```` and `"a"`.
- **Numbers written in different ways are the same.** Pyret reads every number as an exact number, so `1.0` and `1` now generate the same representation, and so do `1e3` and `1000`, and `0.50` and `0.5`. A fraction such as `1/2` keeps its text.
- **A solution with a rough number, such as `~0.5`, gets Basic's representation**, because the grammar can't parse it. For example, `x = ~0.5` now gets a representation that starts `basic`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Pyret's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'a'` → `"a"`, and ```` ```a``` ```` → `"a"`.
- The blanks at the ends of a string in triple backticks: ```` ```  a  ``` ```` → `"a"`.
- Number syntax: `1.0` → `1`, `1e3` → `1000` and `0.50` → `0.5`.
- Brackets that only group: `(a + b) + c` → `a + b + c`, and `(f(x))` → `f(x)`.
- A `,` or `;` after the last item: `[list: 1, 2,]` → `[list: 1, 2]`, and `{1; 2;}` → `{1; 2}`.
- The `|` before the first variant: `data D: | a | b end` → `data D: a | b end`.
- A lambda in braces: `{(x): x * 2}` → `lam(x): x * 2 end`.
