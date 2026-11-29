# How Rosetta differs from the original Lean representer

Lean had no representer of its own, so the track used Basic, which splits the code into tokens and renames nothing.
These are the Lean-specific changes:

- **Line breaks and indentation no longer matter.** Basic kept each line and the depth of its indentation. For example, `def f (x : Nat) : Nat :=` with `x + 1` on the next line used to get a different representation from `def f (x : Nat) : Nat := x + 1`, and now they generate the same representation. Lean's parser reads both as the same definition.
- **Unicode and ASCII spellings are the same.** For example, `def f := λ x ↦ x` and `def f := fun x => x` used to get different representations, and now generate the same representation. Lean reads them as the same symbols.
- **`;` and a new line are the same.** For example, a `do` block with `a; b` on one line now generates the same representation as the same block with `a` and `b` on separate lines. Lean's parser reads both as the same block.
- **The `end` lines at the end of the file make no difference**, because Lean closes every namespace and section there. For example, `namespace Leap`, `def f := 1` and `end Leap` now generate the same representation as the same file without `end Leap`.
- **The spaces inside a tactic proof or a syntax quotation now count.** We keep the text of each tactic, such as `simp [helper]`, and each quotation, such as `` `(x + 1) ``, as it is written, so a name defined by the solution also keeps its spelling there. Basic split them into tokens. For example, `by simp [helper]` and `by simp [ helper ]` used to generate the same representation, and now they're different. The grammar reads each tactic as one token, so Rosetta can't look inside it, and [suggestions.md](./suggestions.md) proposes parsing tactics.
- **Each part of a dotted name is renamed on its own.** For example, in `xs.length`, `xs` gets a placeholder if the solution defines it, and `length` keeps its name.
- **A library method implemented in an instance is renamed everywhere.** For example, if a solution implements `toString` in an instance of `ToString`, every `toString` in the solution gets a placeholder. Rosetta renames every name the solution defines, wherever it appears.
- **In a pattern, a name is a variable unless it's a constructor.** A name counts as a constructor if it is the function of an application, such as `some` in `some x`, a dotted name, or one of `none`, `true` and `false`. For example, in `| some x => x`, `x` gets a placeholder and `some` keeps its name.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Lean's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Unicode and ASCII spellings of the same token: `λ x ↦ x` → `fun x => x`, `x ← f` → `x <- f`, `Nat → Nat` → `Nat -> Nat`, `∀ n, p n` → `forall n, p n`, `∃ n, p n` → `exists n, p n`, `⦃α⦄` → `{{α}}` and `(· + 1)` → `(. + 1)`.
- An escape and the character it stands for: `"a\tb"` → `"a` followed by a tab and `b"`. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. An interpolated string keeps its `s!`, `f!` or `m!`, because each one gives a different type, and `'a'` stays apart from `"a"`.
- A block of one statement on its own line: `def f :=` with `x` on the next line → `def f := x`, and `by` with `omega` on the next line → `by omega`.
- `;` in place of a new line: `do a; b` → `a` and `b` on separate lines.
- `where` after `inductive`: `inductive Color where | red` → `inductive Color | red`.
- The `end` lines at the end of the file: `namespace Leap`, `def f := 1` and `end Leap` → `namespace Leap` and `def f := 1`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lean reads `1.0` as a decimal.
- Brackets that only group: `(a % 4 == 0) && b` → `a % 4 == 0 && b`, `f (x)` → `f x` and `f ((g x))` → `f (g x)`. The brackets around a `·` function, such as `(· + 1)`, stay, because they mark where the function starts and ends.
