Rosetta replaces `exercism/ruby-representer` for Ruby.
[The README](../README.md#representer) lists the differences that apply to every language.

- The order of methods in a class, and of keys in a hash, no longer matters.
- `private def a` and `def a` below a `private` line share a representation.
- Every Ruby file the student submitted counts, not only the exercise's listed solution files.
- `|a,|` and `|a|`, and rare escapes such as `"\x41"` and `"A"`, no longer merge.
- `f.(x)` now gets a representation. The old representer crashed on it.

## Solutions that now share a representation

- The order of the methods and other code inside a class or module makes no difference.
  `class A; def a = 1; def b = 2; end` and `class A; def b = 2; def a = 1; end` were two representations. Now they're one.
- The order of the keys in a hash makes no difference.
  `x = {a: 1, b: 2}` and `x = {b: 2, a: 1}` were two representations. Now they're one.
- A method marked with `private def` shares a representation with the same method below a `private` line, and the same goes for `protected` and `public`.
  `private def a = 1` and `private` followed by `def a = 1`, inside a class, were two representations. Now they're one.

## Solutions that no longer share a representation

- Rosetta reads every Ruby file that the student submitted. The old representer only read the files listed in `files.solution` in the exercise's `.meta/config.json`.
  A solution with `leap.rb` and an extra `helper.rb`, and a solution with the same `leap.rb` and no `helper.rb`, were one representation. Now they're two.
- `|a,|` and `|a|` in a block's parameters are now different, because `|a,|` takes an array's first element.
  `pairs.map { |a,| a }` and `pairs.map { |a| a }` were one representation. Now they're two.
- Rosetta reads only the escapes used in real solutions: `\n`, `\t`, `\s`, `\e`, `\0`, `\\`, `\"`, `\'` and `\#`. Any other escape keeps its spelling.
  `x = "\x41"` and `x = "A"` were one representation. Now they're two.

## Solutions that now get a representation

- A solution that calls a lambda or proc with `.()` now gets a representation. The old representer crashed on it.
  `f.(x)` had no representation. Now it shares one with `f.call(x)`.

## Other changes

- The methods defined with `attr_reader`, `attr_writer` and `attr_accessor` keep their names, because these are calls and a call defines no name. The old representer replaced the calls to such a method with a placeholder, but kept the name in `attr_reader :size`, so the groups stay the same.
  In `attr_reader :size` and `def area = size * 2`, the old representer replaced `size` in `area` with a placeholder. Now `size` stays.

## Spellings that share a representation

Ruby's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The old representer did the same, apart from brackets that only group and the `.()` call above.

- Quote style: `'you'` → `"you"`, `%q(you)` → `'you'`, `%Q(you)` → `"you"` and `?a` → `"a"`.
- An escape and the character it stands for: `'a\'b'` → `"a'b"`, and `"a\sb"` → `"a b"`.
- A heredoc and the string it makes: `<<~TEXT` with the indented line `hello` → `"hello\n"`.
- Symbol spelling: `:"a"` → `:a`.
- Word lists: `%w[a b]` → `["a", "b"]`, and `%i[a b]` → `[:a, :b]`.
- Hash keys: `{:a => 1}` → `{a: 1}`, `{"a": 1}` → `{a: 1}` and `{a:}` → `{a: a}`.
- Regex spelling: `%r{a}` → `/a/`, and `/a/mi` → `/a/im`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `037` → `31`, `0o37` → `31`, `0b11` → `3`, `0d10` → `10`, `1.50` → `1.5` and `1e3` → `1000.0`.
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
