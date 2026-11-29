Kotlin had no representer of its own, so the track used Basic, and Rosetta now replaces Basic for Kotlin.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference.
- A name in backticks shares a representation with the same name without them.
- `$a` and `${a}`, and a raw string and an ordinary string with the same value, give the same representation.
- Escapes, number spellings, trailing commas and `;` make no difference.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the width of its indentation.
  `fun f() = 1` and `fun f() =` with `1` on the next line were two representations. Now they're one.
- A name in backticks is the same name without them.
  ``fun f(`n`: Int) = `n` `` and `fun f(n: Int) = n` were two representations. Now they're one.
- `$a` and `${a}` in a string give the same representation.
  `"One for ${name}, one for me."` and `"One for $name, one for me."` were two representations. Now they're one.
- A raw string and an ordinary string with the same value give the same representation.
  `"""you"""` and `"you"` were two representations. Now they're one.
- A character written with an escape shares a representation with the character itself.
  `'\u0041'` and `'A'` were two representations. Now they're one.
- A trailing comma and a `;` at the end of a statement make no difference.
  `listOf(1, 2,);` and `listOf(1, 2)` were two representations. Now they're one.

## Spellings that share a representation

Kotlin's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Quote style: `"""you"""` → `"you"`. A raw string reads no escapes, so `"""a\nb"""` keeps its backslash.
- An escape and the character it stands for: `"\u0041"` → `"A"`, and `'\u0041'` → `'A'`.
- Braces around a name in a string: `"a${b}"` → `"a$b"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
- The case of a number's suffix: `1.5F` → `1.5f`, `1U` → `1u` and `1UL` → `1uL`.
- Number spelling with a suffix: `1_000L` → `1000L`, and `0x10L` → `16L`.
- Backticks around a name: `` `n` `` → `n`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `(Int)` → `Int` in a type.
- A trailing comma after the last item: `listOf(1, 2,)` → `listOf(1, 2)`.
- A `;` at the end of a statement: `val n = 1;` → `val n = 1`.
