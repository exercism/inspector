# Crystal's transition

This file says how the Crystal outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old Crystal representer (`exercism/crystal-representer`), which parsed the solution with the Crystal compiler, renamed the names the solution defines, sorted the methods, and printed the tree back as Crystal code.
It differs from the old representer in the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and in these ways:

- **Imports.** The old representer kept each `require`. Rosetta drops them.
- **Spellings.** The old representer printed the code in the compiler's own layout. Rosetta writes each string as its value, keeping its interpolations, and each number as its value, so `1_000` and `1000` are the same, and so are `0x1F` and `31`. It drops a number's type suffix if it names the type the number has anyway, so `1_i32` is `1` and `2.0_f64` is `2.0`. It also drops brackets that only group, and the empty brackets of a call, so `f()` is `f`.
- **Accessors.** `getter :count` and `getter count` are the same here, and so are the `setter` and `property` forms. The old representer kept the symbol, so the two stayed apart.
- **Order.** Rosetta and the old representer both sort the methods inside each class, module and struct, and at the top of the file, and put them in the places where methods were. The old representer sorted them by their names before renaming them, so two solutions that named their methods differently could get different orders. Rosetta sorts them by their code, with the renamed names left out.
- **Names.** Rosetta and the old representer both rename the names the solution defines, wherever they appear, and give `@count`, `@@count` and `count` the same placeholder. Rosetta also renames the members of an enum, the type variables of a generic type (`T` in `class Box(T)`) and the type variables of `forall`, which the old representer kept.

## Spellings that share a representation

Crystal's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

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

Rosetta also gives the same representation to an accessor's name written as a symbol or as a call: `getter :count` → `getter count`. Crystal's parser reads these differently, and the `getter` macro gives them the same meaning.

## Analysis

The analysis replaces the old Crystal analyzer (`exercism/crystal-analyzer`), for the 16 exercises it covered.
It gives the same comment keys, params and types, apart from these differences.

- The old analyzer ran Ameba, Crystal's linter, on every solution, and passed on its messages (`crystal.ameba.*`). This analysis doesn't run a linter.
- The old analyzer celebrated a solution that matched the exemplar (`crystal.general.same_as_exemplar`). The website gives that comment.
- A reuse comment (`crystal.general.reuse`) holds if the method uses the helper anywhere. The old analyzer looked for a call to the helper, so it always gave the comment for a constant, such as chess-game's `FILES` and `RANKS`, and for castle-dinner's `check_drink?`.
- Castle-dinner's `use_or` and `uses_or` look for `||` in `replace_drink`. The old analyzer never found `||`, so it gave `use_or` to every solution.
- Darts' `uses_hypot` holds for a call to `Math.hypot`. The old analyzer gave it when a variable was named `hypot`. Darts' `hypot` also holds for `Math.sqrt`, which its text names.
- Gigasecond's `pow` holds only for `10 ** 9` (or `10.0 ** 9`), because its text suggests writing the value as `1e9`. The old analyzer gave it for any `**`.
- Navigation-computer's `to_i` holds for any integer literal converted with `to_i`, `to_i64` or a similar method. The old analyzer only looked at three named constants.
- Two-fer's `incorrect_default_param` holds if the parameter's default isn't `"you"`. The old analyzer also gave it to a solution with no default, such as one that overloads `two_fer`.
- Crystal-hunter's `true_false` also holds for `!=`, and for a boolean on the left, such as `true == x`.
- Leap's `do_not_use_if_statement` also holds for `unless`.
- Sieve's `do_not_use_div_rem` also holds for `//`.
- Weighing-machine's `missing_method` holds if the class doesn't use `getter precision`, `setter metric` or `property weight`. The comment is essential, so the analysis ends with the first one missing. The old analyzer gave all three, and accepted any call with an argument named after the property.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments and `require` lines by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the `require` statements at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
