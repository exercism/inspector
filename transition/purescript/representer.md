Rosetta replaces Basic, the token-based representation that PureScript used before, because PureScript had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of the module, functions, types, classes, constructors, record labels and variables chosen by the student make no difference.
- Line breaks and indentation make no difference.
- The Unicode symbols, such as `→`, share a representation with the ASCII ones.
- A record pun shares a representation with the field written in full.
- `"""you"""` and `"you"`, and `0xFF` and `255`, share a representation.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are the module, functions, operators, values, parameters, the variables in patterns, types, classes, instances, constructors, record labels and type variables. The methods in an instance keep their names, because the class defines them. If the solution defines the class, its signatures define the names, so they get placeholders.
  `isLeap year = mod year 4 == 0` and `isLeapYear y = mod y 4 == 0`, each with its signature, were two representations. Now they're one.
- Line breaks and indentation make no difference.
  `f = 1` on one line and `f =` with `1` indented on the next line were two representations. Now they're one.
- The Unicode spellings (`∷`, `→`, `←`, `⇒`, `∀`) share a representation with the ASCII ones, because the compiler reads them the same.
  `f :: Int → Int` and `f :: Int -> Int` were two representations. Now they're one.
- Brackets that only group make no difference. Brackets around an operator expression, or around a negation inside an operator expression or an operator section, stay, because the grammar reads every chain of operators from the left, whatever the operators' fixity.
  `f x = g ((h x))` and `f x = g (h x)` were two representations. Now they're one. `(a + b) * c` and `a + b * c` are still two.
- A record pun shares a representation with the field written in full, in a record and in a pattern.
  `f x = { x }` and `f x = { x: x }` were two representations. Now they're one.
- Each string is written as its value, with its `\n`, `\r`, `\t`, `\\`, `\"` and `\'` escapes read. Any other escape keeps its spelling. A character keeps its quotes, so `'a'` and `"a"` stay apart.
  `f = """you"""` and `f = "you"` were two representations. Now they're one.
- Each number is written as its value. `1` and `1.0` stay apart, because PureScript reads `1` as an Int and `1.0` as a Number.
  `f = 0xFF` and `f = 255` were two representations. Now they're one, and so are `1_000` and `1000`.

## Spellings that share a representation

PureScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Unicode symbols: `∷` → `::`, `→` → `->`, `∀` → `forall`, `⇒` → `=>` and `←` → `<-`.
- Quote style: `"""you"""` → `"you"`.
- An escape and the character it stands for: `"a\"b"` → `"""a"b"""`.
- Number spelling: `1_000` → `1000`, `0xFF` → `255`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `g ((h x))` → `g (h x)`, and `-(x)` → `-x`.
- A record pun: `{ x }` → `{ x: x }`.
