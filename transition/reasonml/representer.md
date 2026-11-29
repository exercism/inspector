# How Rosetta differs from the original ReasonML representer

ReasonML had no representer of its own, so it used Basic, the token-based representation.
These are the ReasonML-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are values, functions, operators, parameters and their labels, the variables in patterns and loops, types, constructors, exceptions, record fields, type variables, modules, module types and functor parameters. For example, `let f = (a, b) => a + b;` and `let g = (x, y) => x + y;` used to get different representations, and now generate the same representation.
- **Line breaks, `;`, trailing commas and the `|` before the first constructor of a type no longer matter.** For example, `type t = | A | B` and `type t = A | B` now generate the same representation.
- **The ways to write a function's parameters no longer matter.** Reason's parser reads `x => e` as `(x) => e`, and `a => b => e` as `(a, b) => e`. For example, `let f = a => b => a + b;` and `let f = (a, b) => a + b;` now generate the same representation.
- **Braces around one expression no longer matter**, and nor do the braces around the body of a `switch` case. For example, `x => { x + 1 }` and `x => x + 1` now generate the same representation, and so do `| A => { 1 }` and `| A => 1`.
- **A punned label or record field is the same as the one written in full.** For example, `f(~n)` and `f(~n=n)` now generate the same representation, and so do `{name}` and `{name: name}`.
- **The fast pipe is the same as its older spelling.** For example, `x->f` and `x |. f` now generate the same representation.
- **A local open stays, although we drop the `open` statements**, because it changes which names the code uses. For example, `List.(rev(xs))` and `rev(xs)` get different representations. Basic dropped the `open` statements too.
- **A string is written as its value, apart from Unicode strings.** Its `\n`, `\t`, `\r`, `\b`, `\\`, `\"`, `\'` and `\ ` escapes are read, so `{|say "hi"|}` and `"say \"hi\""` now generate the same representation. Any other escape stays as it is written. A `{j|...|j}` or `{js|...|js}` string keeps its delimiter, because BuckleScript reads those as Unicode strings and reads the `$` in a `{j|...|j}` string as a variable. A character keeps its text, so `'a'` and `"a"` stay apart.
- **A number is written as its value, apart from a number with a type suffix.** For example, `0x1F` and `31` now generate the same representation. An integer stays apart from a float, and a number with a type suffix such as `10L` keeps its text.
- **Only `.re` files count.** We ignore any `.rei` interface file. An interface file only lists what the `.re` file defines, so it says nothing about the approach.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Reason's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- Quote style: `{|you|}` → `"you"`.
- A backslash at the end of a line inside a string: `"a\` followed by a new line and `b"` → `"ab"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b101` → `5`, `1.` → `1.0`, `1.50` → `1.5` and `1e3` → `1000.`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, `g((x))` → `g(x)`, and `switch (x) {...}` → `switch x {...}`.
- A `|` before the first constructor: `type t = | A | B` → `type t = A | B`.
- A `;` or `,` after the last item: `[1, 2,]` → `[1, 2]`, and `{ a; b; }` → `{ a; b }`.
- A `;` after a statement at the end of a line: `let a = 1;` → `let a = 1`.
- One parameter without brackets: `x => x + 1` → `(x) => x + 1`.
- A function that returns a function: `a => b => a + b` → `(a, b) => a + b`.
- Braces around one expression: `x => { x + 1 }` → `x => x + 1`, and `| A => { 1 }` → `| A => 1`.
- A `switch` case with several statements: `| A => { g(x); 1 }` → `| A => g(x); 1`.
- A punned label or record field: `(~n) => n` → `(~n as n) => n`, `f(~n)` → `f(~n=n)`, `f(~n?)` → `f(~n=?n)`, and `{name}` → `{name: name}`.
- The fast pipe: `x->f` → `x |. f`.
- Spaces inside an operator in brackets: `( + )` → `(+)`.
