Rosetta replaces Basic for Groovy, because Groovy had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- A call without brackets shares a representation with the same call with brackets.
- A closure after a call's brackets shares a representation with the same closure inside them.
- `def`, `var` and leaving out `def` after `static` give the same representation.
- Map keys with and without quotes, and the two `for` loops over a collection, give the same representation.
- Quote styles, escapes and number spellings that give the same value give the same representation.

## Solutions that now share a representation

- A call without brackets shares a representation with the same call with brackets.
  `collection.collect func` and `collection.collect(func)` were two representations. Now they're one.
- A closure written after a call's brackets shares a representation with the same closure inside them.
  `list.inject(0) { s, x -> s + x }` and `list.inject(0, { s, x -> s + x })` were two representations. Now they're one.
- `def` and `var` share a representation, and so do a method with `static def` and the same method with `static` alone.
  `static def colors = ["black", "brown"]` and `static colors = ["black", "brown"]` were two representations. Now they're one.
- A map key or named argument written as a name shares a representation with the same key in quotes.
  `[a: 1]` and `['a': 1]` were two representations. Now they're one.
- The two loops over a collection share a representation.
  `for (x : xs) { println x }` and `for (x in xs) { println x }` were two representations. Now they're one.
- The braces around an interpolated name or property make no difference.
  `"a${b}"` and `"a$b"` were two representations. Now they're one, and so are `"${a.b}"` and `"$a.b"`.

## Spellings that share a representation

Groovy's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `'''you'''` → `"you"`, `"""you"""` → `"you"`, and `/you/` → `"you"`.
- An escape and the character it stands for: `"\u0041"` → `"A"`, `"\101"` → `"A"`, `'it\'s'` → `"it's"`, and `/a\/b/` → `"a/b"`. A slashy string reads only the escape of its own delimiter, so `/\d/` keeps its backslash.
- Braces around an interpolation: `"a${b}"` → `"a$b"`, and `"a${b.c}"` → `"a$b.c"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0` and `1.5G` → `1.5`. A `Long`, a `BigInteger`, a `Float` and a `Double` keep their suffix, so `1`, `1L`, `1G`, `1.0f` and `1.0d` stay apart.
- The case of a number's suffix: `1.5F` → `1.5f`, `1D` → `1.0d`, `1l` → `1L` and `1g` → `1G`.
- `def` and `var`, which declare no type: `var x = 1` → `def x = 1`, `static def f()` → `static f()`, and `def f(def a)` → `def f(a)`.
- A call without brackets: `println "a"` → `println("a")`, and `a.b c, d` → `a.b(c, d)`.
- A closure after a call's brackets: `list.inject(0) { s, x -> s + x }` → `list.inject(0, { s, x -> s + x })`, and `list.each { it }` → `list.each({ it })`.
- A map key or named argument that is a name: `[a: 1]` → `['a': 1]`, and `f(a: 1)` → `f('a': 1)`.
- The two loops over a collection: `for (x : xs)` → `for (x in xs)`.
- The two ways to give an assertion a message: `assert a, "m"` → `assert a : "m"`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` at the end of a statement: `def n = 1;` → `def n = 1`.
