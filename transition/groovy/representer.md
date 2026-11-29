# How Rosetta differs from the original Groovy representer

Groovy had no representer of its own, so the track used Basic. These are the Groovy-specific changes from Basic:

- **A call without brackets is the same as the call with brackets.** For example, `collection.collect func` and `collection.collect(func)` used to get different representations, and now generate the same representation. Groovy's parser reads both as the same call.
- **A closure after a call's brackets is the same as the closure inside them.** For example, `list.inject(0) { s, x -> s + x }` and `list.inject(0, { s, x -> s + x })` now generate the same representation. Groovy passes the closure as the last argument either way.
- **`def`, `var` and leaving out `def` after `static` are the same.** For example, `static def colors = ["black", "brown"]` and `static colors = ["black", "brown"]` now generate the same representation. Groovy reads them all as the same declaration.
- **A map key or named argument written as a name is the same as the key in quotes.** For example, `[a: 1]` and `['a': 1]` now generate the same representation. Groovy reads a key written as a name as a string.
- **The two loops over a collection are the same.** For example, `for (x : xs) { println x }` and `for (x in xs) { println x }` now generate the same representation. Groovy reads `:` and `in` in a `for` loop the same way.
- **The braces around an interpolated name or property make no difference.** For example, `"a${b}"` and `"a$b"` now generate the same representation, and so do `"${a.b}"` and `"$a.b"`. Groovy reads each pair as the same string.
- **Quote styles, escapes and number syntax that give the same value generate the same representation.** The list below gives each one.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Groovy's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `'you'` → `"you"`, `'''you'''` → `"you"`, `"""you"""` → `"you"`, and `/you/` → `"you"`.
- An escape and the character it stands for: `"\u0041"` → `"A"`, `"\101"` → `"A"`, `'it\'s'` → `"it's"`, and `/a\/b/` → `"a/b"`. A slashy string reads only the escape of its own delimiter, so `/\d/` keeps its backslash.
- Braces around an interpolation: `"a${b}"` → `"a$b"`, and `"a${b.c}"` → `"a$b.c"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0b11` → `3`, `1.50` → `1.5`, `1e3` → `1000.0` and `1.5G` → `1.5`. A `Long`, a `BigInteger`, a `Float` and a `Double` keep their suffix, so `1`, `1L`, `1G`, `1.0f` and `1.0d` stay apart.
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
