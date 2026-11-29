# How Rosetta differs from the original YAMLScript representer

YAMLScript had no representer of its own, so it used Basic, the token-based representation.
Rosetta writes the forms that the YAMLScript compiler gives before it hands them to Clojure.
These are the YAMLScript-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions, parameters, the variables of assignments, the names bound by `let`, `loop`, `for` and similar forms, and the names that a vector takes apart. Names that the solution doesn't define keep their names, such as `map` and `str/join`. A name inside an interpolated string keeps its text, because the grammar gives the string as one token. For example, `defn f(total): total` and `defn g(sum): sum` used to get different representations, and now generate the same representation.
- **Line breaks and indentation no longer matter, and nor do brackets that only group an operator expression.** For example, `(x % 4) == 0` and `x % 4 == 0` now generate the same representation.
- **A mapping pair, a call and a list are the same call**, because the compiler turns each into the same Clojure form. For example, `die: 'a'`, `die('a')` and `(die 'a')` now generate the same representation. The list below has more of these.
- **Every `use:` counts as an import.** For example, `use: clojure.string` followed by a function, and the same function on its own, now generate the same representation.
- **Every string is written as its value.** For example, `'a'` and `"a"` now generate the same representation. An interpolated string such as `"One for $name"` keeps its text, and stays apart from the same text in single quotes, which doesn't interpolate.
- **Every number is written as its value.** `017` is the octal 15, as Clojure reads it. An integer stays apart from a decimal. For example, `0.90` and `0.9` now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

The YAMLScript compiler turns each of these pairs into the same Clojure, so Rosetta gives them one representation.

- The two version tags: `!YS-v0` → `!yamlscript/v0`.
- A mapping pair, a call and a list: `die: 'a'`, `(die 'a')` → `die('a')`, and `pow 2: x - 1` → `pow(2 (x - 1))`.
- A mapping below a key, with its pairs as the call's last arguments: `when x:` with `say: 'a'` on the next line → `when(x say('a'))`.
- A `=>` key and its value: `=>: x` → `x`.
- A key that ends with an operator, and the operator between the key and the value: `(x > 1) ||:` with `die: 'a'` below it → `(x > 1) || die('a')`.
- A value that starts with a method call, and the same call on the key: `uc(s):` with `.split()` below it → `uc(s).split()`.
- A `_` in a key, and the value in its place: `filter _ xs: odd?` → `filter(odd? xs)`.
- The postfix operators and the methods they stand for: `x.#` → `x.count()`, `x.?` → `x.truey?()`, `x.!` → `x.falsey?()`, `x.++` → `x.inc()`, `x.--` → `x.dec()` and `x.@` → `x.deref()`.
- A `:` call and a method call: `x:f` → `x.f()`.
- The words after a binding form, and one vector of them: `loop i 0:` → `loop [i 0]:`.
- The words after a test form, and one call of them: `when a b c:` → `when (a b c):`.
- The `then` and `else` of an `if`, and its branches: `if x:` with `then: 1` and `else: 2` below it → `if x 1: 2`.
- The last clause of `cond`, `case`, `condp` and `condf`: `else:` → `=>:`, and in `cond`, `:else` → `=>:`.
- A chain of one operator, with or without brackets around it: `(1 <= x <= 3)` → `1 <= x <= 3`. A bracket inside the chain keeps its own expression, so `(a + b) + c` and `a + b + c` stay apart.
- Quote style: `'It''s'` → `"It's"`.
- The escapes `\\`, `\"`, `\n` and `\t`, and the characters they stand for: `"a\tb"` → the same string written with a real tab.
- Number syntax: `0.90` → `0.9`, `1e3` → `1000.0` and `017` → `15`.
