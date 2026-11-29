Rosetta replaces Basic for Lean, because Lean had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks and indentation make no difference.
- Unicode and ASCII spellings, such as `λ x ↦ x` and `fun x => x`, share a representation.
- `;` and a new line share a representation, and so do `inductive Color where` and `inductive Color`.
- The spaces inside a tactic proof now count, and a name inside one keeps its spelling.

## Solutions that now share a representation

- Line breaks and indentation make no difference. Basic kept each line and the depth of its indentation.
  `def f (x : Nat) : Nat :=` with `x + 1` on the next line and `def f (x : Nat) : Nat := x + 1` were two representations. Now they're one.
- The Unicode and ASCII spellings of the same token share a representation.
  `def f := λ x ↦ x` and `def f := fun x => x` were two representations. Now they're one.
- A `;` between statements shares a representation with a new line.
  A `do` block with `a; b` on one line and the same block with `a` and `b` on separate lines were two representations. Now they're one.
- The `end` lines at the end of the file make no difference, because Lean closes every namespace and section at the end of the file.
  `namespace Leap`, `def f := 1` and `end Leap`, and the same file without `end Leap`, were two representations. Now they're one.

## Solutions that no longer share a representation

- Rosetta keeps the text of each tactic, such as `simp [helper]`, and of each syntax quotation, such as `` `(x + 1) ``, as it is written. So the spaces inside them count, and a name defined by the solution keeps its spelling there. Basic split them into tokens.
  `by simp [helper]` and `by simp [ helper ]` were one representation. Now they're two.

## Other changes

- Rosetta splits a dotted name such as `xs.length` into its parts, and renames each part defined by the solution, so `xs` gets a placeholder there and `length` keeps its name.
- If a solution implements a method of a library class in an instance, such as `toString`, that name gets a placeholder everywhere in the solution.
- In a pattern, a name is a variable unless it is the function of an application, such as `some` in `some x`, a dotted name, or one of `none`, `true` and `false`.
  In `| some x => x`, `x` gets a placeholder and `some` keeps its name.

## Spellings that share a representation

Lean's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic gave each pair two representations.

- Unicode and ASCII spellings of the same token: `λ x ↦ x` → `fun x => x`, `x ← f` → `x <- f`, `Nat → Nat` → `Nat -> Nat`, `∀ n, p n` → `forall n, p n`, `∃ n, p n` → `exists n, p n`, `⦃α⦄` → `{{α}}` and `(· + 1)` → `(. + 1)`.
- An escape and the character it stands for: `"a\tb"` → `"a` followed by a tab and `b"`. Rosetta reads `\n`, `\t`, `\\` and `\"`, and any other escape keeps its spelling. An interpolated string keeps its `s!`, `f!` or `m!`, because each one gives a different type, and `'a'` stays apart from `"a"`.
- A block of one statement on its own line: `def f :=` with `x` on the next line → `def f := x`, and `by` with `omega` on the next line → `by omega`.
- `;` in place of a new line: `do a; b` → `a` and `b` on separate lines.
- `where` after `inductive`: `inductive Color where | red` → `inductive Color | red`.
- The `end` lines at the end of the file: `namespace Leap`, `def f := 1` and `end Leap` → `namespace Leap` and `def f := 1`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31` and `1e3` → `1000.0`. `1` and `1.0` stay apart, because Lean reads `1.0` as a decimal.
- Brackets that only group: `(a % 4 == 0) && b` → `a % 4 == 0 && b`, `f (x)` → `f x` and `f ((g x))` → `f (g x)`. The brackets around a `·` function, such as `(· + 1)`, stay, because they mark where the function starts and ends.
