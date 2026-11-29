# How Rosetta differs from the original Ruby representer

These are the Ruby-specific changes:

- **The order of methods in a class or module no longer matters.** For example, `class A; def a = 1; def b = 2; end` and `class A; def b = 2; def a = 1; end` used to get different representations, and now generate the same representation.
- **The order of keys in a hash no longer matters.** For example, `x = {a: 1, b: 2}` and `x = {b: 2, a: 1}` now generate the same representation.
- **`private def` and a `private` line are the same.** `private def a = 1` and `private` followed by `def a = 1` now generate the same representation, and the same goes for `protected` and `public`.
- **Every Ruby file the student submits counts.** The original representer only read the files listed in the exercise's `.meta/config.json`, so a solution with an extra `helper.rb` used to generate the same representation as one without it. Now they're different, because the code in the extra file is part of how the solution works.
- **`|a,|` and `|a|` are now different**, because `|a,|` takes an array's first element. `pairs.map { |a,| a }` and `pairs.map { |a| a }` used to generate the same representation.
- **Rare escapes keep their spelling.** We only read the escapes used in real solutions (`\n`, `\t`, `\s`, `\e`, `\0`, `\\`, `\"`, `\'` and `\#`), so `x = "\x41"` and `x = "A"` no longer generate the same representation.
- **`f.(x)` now gets a representation**, the same as `f.call(x)`. The original representer crashed on it.
- **Methods made by `attr_reader`, `attr_writer` and `attr_accessor` keep their names.** In `attr_reader :size` and `def area = size * 2`, the original representer replaced `size` in `area` with a placeholder. Now `size` stays. The groups are the same as before, because the original representer kept the name in `attr_reader :size` too.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Ruby's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from brackets that only group and the `.()` call above.

- Quote style: `'you'` → `"you"`, `%q(you)` → `'you'`, `%Q(you)` → `"you"` and `?a` → `"a"`.
- An escape and the character it stands for: `'a\'b'` → `"a'b"`, and `"a\sb"` → `"a b"`.
- A heredoc and the string it makes: `<<~TEXT` with the indented line `hello` → `"hello\n"`.
- Symbol spelling: `:"a"` → `:a`.
- Word lists: `%w[a b]` → `["a", "b"]`, and `%i[a b]` → `[:a, :b]`.
- Hash keys: `{:a => 1}` → `{a: 1}`, `{"a": 1}` → `{a: 1}` and `{a:}` → `{a: a}`.
- Regex spelling: `%r{a}` → `/a/`, and `/a/mi` → `/a/im`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `037` → `31`, `0o37` → `31`, `0b11` → `3`, `0d10` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`.
- Brackets around a call's arguments: `puts(x)` → `puts x`, and `a.b()` → `a.b`.
- Empty brackets after a method's name: `def f()` → `def f`.
- `::` before a method: `A::b` → `A.b`.
- An implicit `call`: `f.(x)` → `f.call(x)`.
- A modifier and its block: `x = 1 if y` → `if y` with `x = 1` inside, and the same for `unless`, `while` and `until`.
- A ternary and its `if`: `y ? a : b` → `if y then a else b end`.
- `elsif` and an `if` inside `else`: `elsif c` → `else` with `if c` inside.
- `unless` with an `else` and the `if` with its branches swapped: `unless x then a else b end` → `if x then b else a end`.
- The word operators: `(a and b)` → `(a && b)`, `(a or b)` → `(a || b)` and `not a` → `!a`.
- Block style: `do |x| ... end` → `{ |x| ... }`.
- A stabby lambda: `->(a) { a }` → `lambda { |a| a }`.
- An endless method: `def f = 1` → `def f` with `1` in its body.
- `then` after a condition: `if a then b end` → `if a` with `b` on the next line.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` at the end of a statement: `x = 1;` → `x = 1`.
