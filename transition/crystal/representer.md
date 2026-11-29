# How Rosetta differs from the original Crystal representer

These are the Crystal-specific changes:

- **The order of methods no longer depends on the names chosen by the student.** Rosetta and the original representer both sort the methods inside each class, module and struct, and at the top of the file. The original representer sorted them by their names before renaming them, so two solutions that named their methods differently could get different orders. Rosetta sorts them by their code, with the renamed names left out. For example, a class with `def first` returning 1 and `def second` returning 2, and a class with `def zeta` returning 1 and `def alpha` returning 2, used to get different representations, and now generate the same representation.
- **An accessor's name written as a symbol and the name written as a call are the same**, for `getter`, `setter` and `property`. Crystal's parser reads these differently, and the macro gives them the same meaning. For example, `getter :count` and `getter count` now generate the same representation.
- **The empty brackets of a call no longer matter.** For example, `g()` and `g` now generate the same representation.
- **Rosetta renames the members of an enum, the type variables of a generic type and the type variables of `forall`.** The original representer kept their names. For example, `enum Color` with `Red` and `Green`, and `enum Colour` with `Rot` and `Gruen`, now generate the same representation. So do `class Box(T)` and `class Box(U)`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Crystal's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from brackets that only group, the empty brackets of a call, an accessor's name written as a symbol, and decimals such as `1.50` and `1e3`.

- Quote style: `%q(you)` → `"you"`, `%(a b)` → `"a b"`, and `%w(a b)` → `["a", "b"]`.
- An escape and the character it stands for: `"\x41"` → `"A"`, and `"\u{41}"` → `"A"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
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
