# How Rosetta differs from the original Wren representer

The original representer parsed the solution with the Lezer Wren grammar, replaced the names of classes, methods and variables with placeholders, and wrote each token with spaces between them.

These are the Wren-specific changes:

- **Rosetta renames every name the solution defines, and keeps every other name.** The original representer kept the names of Wren's core classes (such as `List`, `Num` and `Random`) and the method name `new`, and kept the name of a method called after a dot, as in `board.size`. Rosetta also renames a method called `new` or `toString` if the solution defines it. For example, a class with `construct new(x)` and `toString`, and the same class with `construct make(y)` and `show`, now generate the same representation.
- **Every string is written as its value.** A string with interpolations keeps them, with the text between them as values. The original representer wrote each string as it was written. For example, `"""you"""` and `"you"` used to get different representations, and now generate the same representation, and so do `"\u0041"` and `"A"`. Rosetta only reads the common escapes (`\n`, `\r`, `\t`, `\0`, `\a`, `\b`, `\e`, `\f`, `\v`, `\\`, `\"`, `\%`, `\uHHHH` and `\UHHHHHHHH`), so `"\x41"` and `"A"` get different representations.
- **Every number is written as its value.** The original representer wrote each number as it was written. Every Wren number is a double, so for example `1.0` and `1` now generate the same representation, and so do `0x1F` and `31`.
- **Brackets that only group no longer matter, and every body has braces.** The original representer kept every bracket. Rosetta puts braces around the body of each `if`, `else`, `while` and `for`. For example, `(a * b) + c` and `a * b + c` now generate the same representation, and so do `if (a) return 1` and `if (a) { return 1 }`.
- **The order of a map's entries no longer depends on the names chosen by the student.** Rosetta and the original representer both sort the entries of a map literal. The original representer sorted them by the text of each key before renaming it. Rosetta sorts them by their code, with the renamed names left out. For example, `{first: 1, second: 2}` and `{zeta: 1, alpha: 2}`, with each key a variable defined by the solution, used to get different representations, and now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Wren's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- A raw string and the same string in plain quotes: `"""you"""` → `"you"`, and `"""a\n"""` → `"a\\n"`.
- An escape in a string and the character it stands for: `"\u0041"` → `"A"`, and `"a\nb"` → the string with a real line break.
- Number syntax: `0x1F` → `31`, `1.50` → `1.5`, `1e3` → `1000` and `1.0` → `1`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- Braces around the body of an `if`, `else`, `while` or `for`: `if (a) return 1` → `if (a) { return 1 }`, and `else if (c) return 2` → `else { if (c) { return 2 } }`.
