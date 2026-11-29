# How Rosetta differs from the original Kotlin representer

Kotlin had no representer of its own, so the track used Basic. These are the Kotlin-specific changes from Basic:

- **Line breaks and indentation make no difference.** Basic kept each line and the width of its indentation. For example, `fun f() = 1` and `fun f() =` with `1` on the next line used to get different representations, and now generate the same representation.
- **A name in backticks is the same name without them.** For example, ``fun f(`n`: Int) = `n` `` and `fun f(n: Int) = n` now generate the same representation.
- **`$a` and `${a}` in a string are the same.** For example, `"One for ${name}, one for me."` and `"One for $name, one for me."` now generate the same representation.
- **A raw string and an ordinary string with the same value are the same.** For example, `"""you"""` and `"you"` now generate the same representation.
- **A character written with an escape is the same as the character itself.** For example, `'A'` and `'A'` now generate the same representation.
- **A trailing comma and a `;` at the end of a statement make no difference.** For example, `listOf(1, 2,);` and `listOf(1, 2)` now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Kotlin's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `"""you"""` → `"you"`. A raw string reads no escapes, so `"""a\nb"""` keeps its backslash.
- An escape and the character it stands for: `"\u0041"` → `"A"`, and `'\u0041'` → `'A'`.
- Braces around a name in a string: `"a${b}"` → `"a$b"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
- The case of a number's suffix: `1.5F` → `1.5f`, `1U` → `1u` and `1UL` → `1uL`.
- Number spelling with a suffix: `1_000L` → `1000L`, and `0x10L` → `16L`.
- Backticks around a name: `` `n` `` → `n`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `(Int)` → `Int` in a type.
- A trailing comma after the last item: `listOf(1, 2,)` → `listOf(1, 2)`.
- A `;` at the end of a statement: `val n = 1;` → `val n = 1`.
