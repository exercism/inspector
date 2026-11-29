Rosetta replaces `exercism/crystal-representer` for Crystal.
[The README](../README.md#representer) lists the differences that apply to every language.

- The order of methods no longer depends on the names the student chose.
- `getter :count` and `getter count` share a representation, and so do the `setter` and `property` forms.
- The empty brackets of a call make no difference, so `g()` and `g` share a representation.
- The members of an enum and the type variables of a generic type are renamed.

## Solutions that now share a representation

- Rosetta and the old representer both sort the methods inside each class, module and struct, and at the top of the file. The old representer sorted them by their names before renaming them, so two solutions that named their methods differently could get different orders. Rosetta sorts them by their code, with the renamed names left out.
  A class with `def first` returning 1 and `def second` returning 2, and a class with `def zeta` returning 1 and `def alpha` returning 2, were two representations. Now they're one.
- An accessor's name written as a symbol shares a representation with the name written as a call, for `getter`, `setter` and `property`. Crystal's parser reads these differently, and the macro gives them the same meaning.
  `getter :count` and `getter count` were two representations. Now they're one.
- The empty brackets of a call make no difference.
  `g()` and `g` were two representations. Now they're one.
- Rosetta renames the members of an enum, the type variables of a generic type and the type variables of `forall`. The old representer kept their names.
  `enum Color` with `Red` and `Green`, and `enum Colour` with `Rot` and `Gruen`, were two representations. Now they're one. So were `class Box(T)` and `class Box(U)`.

## Spellings that share a representation

Crystal's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from brackets that only group, the empty brackets of a call, an accessor's name written as a symbol, and decimals such as `1.50` and `1e3`.

- Quote style: `%q(you)` → `"you"`, `%(a b)` → `"a b"`, and `%w(a b)` → `["a", "b"]`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"\u{41}"` → `"A"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- A suffix that names the number's default type: `1_i32` → `1`, and `2.0_f64` → `2.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a call's arguments: `puts(x)` → `puts x`, and `f()` → `f`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `f(a, b,)` → `f(a, b)`.
- A `;` after a statement: `x = 1;` → `x = 1`.
- A modifier and its block: `puts 1 if a` → `if a; puts 1; end`, and the same for `unless`.
- Braces and `do ... end` around a block: `a.each { |x| p x }` → `a.each do |x| p x end`.
- `then` after `when`: `when 1 then y` → `when 1` with `y` on the next line.
- A quoted symbol: `:"abc"` → `:abc`.
- An operator called as a method: `y.**(2)` → `y ** 2`.
- An accessor's name as a symbol or a call: `getter :count` → `getter count`.
