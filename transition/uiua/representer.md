# How Rosetta differs from the original Uiua representer

Uiua had no representer of its own, so the track used Basic. These are the Uiua-specific changes from Basic:

- **Rosetta renames every name defined by a binding, a module or a data definition**, including the fields of a data definition, wherever it appears. Basic renamed none. For example, `Double ← ×2` and `Twice ← ×2` used to get different representations, and now generate the same representation. A name in a module access, such as `Character~Ability`, gets a placeholder too. A name brought in by an import keeps its name.
- **A primitive's name and its glyph are the same**, as Uiua's formatter turns one into the other. A primitive can be written by its name, by a short name such as `ne` for `≠`, or by the start of its name, if that start is at least three letters long and no other primitive's name starts the same way. For example, `F ← reverse`, `F ← rev` and `F ← ⇌` used to get different representations, and now generate the same representation. So do `*` and `×`, `%` and `÷`, and `` ` `` and `¯`. A primitive with no glyph, such as `datetime`, keeps its name.
- **A subscript written with `__` is the same as one in subscript digits.** For example, `+__2` and `+₂` now generate the same representation.
- **`=` at the start of a binding is the same as `←`**, and `=~` and `←~` are the same as `↚`. For example, `F = +1` and `F ← +1` now generate the same representation. A private binding (`↚`) stays apart from a public one (`←`).
- **Line breaks and the spaces between tokens make no difference.** Basic kept the line breaks.
- **Every number is written as its value**, because Uiua stores every number the same way. For example, `1e9` and `1000000000` now generate the same representation, and so do `1.0` and `1`, and `` `3 `` and `¯3`. A fraction such as `1/2` keeps its text.
- **Each string, format string and character is written as its value.** For example, `"a\sb"` and `"a b"` now generate the same representation, and so do `@\s` and `@ `.
- **An import of another file, such as `Lib ~ "lib.ua"`, makes no difference**, because Rosetta drops it.
- **Every Uiua solution will get a new representation**, because Uiua's version goes from Basic's 5 to 6.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Uiua's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as it was written.

- A primitive's name and its glyph: `reverse` → `⇌`, `under un datetime` → `⍜°datetime` and `pi` → `π`.
- A short name of a primitive: `ne` → `≠`, `flat` → `♭` and `fst` → `⊢`.
- The start of a primitive's name: `rev` → `⇌` and `abs` → `⌵`.
- An ASCII spelling of a primitive: `*` → `×`, `%` → `÷` and `` ` `` → `¯`.
- A subscript written with `__`: `+__2` → `+₂` and `+__¯1` → `+₋₁`.
- The ASCII binding arrows: `F = +1` → `F ← +1`, and `F ←~ +1` and `F =~ +1` → `F ↚ +1`.
- An escape in a string or a character and the character it stands for: `"a\sb"` → `"a b"`, `@\s` → `@ ` and `"a\tb"` → a string with a tab.
- Number syntax: `1e9` → `1000000000`, `1.0` → `1`, `1.50` → `1.5` and `` `3 `` → `¯3`.
