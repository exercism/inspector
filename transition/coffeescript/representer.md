# How Rosetta differs from the original CoffeeScript representer

CoffeeScript had no representer of its own, so it used Basic, the token-based representation.
These are the CoffeeScript-specific changes from Basic:

- **Line breaks, indentation, trailing commas and `;` between statements no longer matter.** For example, `f = (x) -> x * 2` and the same function with `x * 2` on the next line used to get different representations, and now generate the same representation. CoffeeScript compiles both to the same JavaScript.
- **The operator words and boolean words are the same as their symbols and values.** For example, `a and b` and `a && b` now generate the same representation, and so do `yes` and `true`. CoffeeScript compiles each word to its symbol or value.
- **`@` and `this` are the same, and so are `::` and `.prototype.`.** For example, `@count` and `this.count` now generate the same representation, and so do `Array::sum = -> 1` and `Array.prototype.sum = -> 1`. `@` is CoffeeScript's shorthand for `this.`, and `::` is its shorthand for `.prototype.`.
- **A call without brackets, and an object without braces, are the same as the bracketed forms.** For example, `g x, y` and `g(x, y)` now generate the same representation, and so do `g a: 1, b: 2` and `g({a: 1, b: 2})`. CoffeeScript adds the brackets and braces when it compiles the code.
- **A condition or loop written after its statement is the same as the block form.** For example, `g() if a` and `if a then g()` now generate the same representation. `unless` and `until` stay apart from `if` and `while`. CoffeeScript compiles both to the same JavaScript.
- **The `...` of a splat can go before or after it.** For example, `g(...a)` and `g(a...)` now generate the same representation. CoffeeScript reads both as the same splat.
- **An assignment that only loads a module counts as an import.** For example, `Leap = require './leap'` followed by `f = -> 1`, and `f = -> 1` on its own, now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

CoffeeScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, `'''you'''` → `"you"`, and `"""you"""` → `"you"`.
- An escaped quote and the quote itself: `'it\'s'` → `"it's"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `.5` → `0.5`, `1.0` → `1` and `1e3` → `1000`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `(x for x in xs)` → `x for x in xs`.
- The operator words: `a and b` → `a && b`, `a or b` → `a || b`, `a is b` → `a == b`, `a isnt b` → `a != b`, and `not a` → `!a`.
- The boolean words: `yes` and `on` → `true`, and `no` and `off` → `false`.
- `@` for `this`: `@` → `this`, and `@count` → `this.count`.
- `::` for `.prototype.`: `Array::sum` → `Array.prototype.sum`.
- A call without brackets: `f x, y` → `f(x, y)`, and `new Error 'm'` → `new Error('m')`.
- An object without braces: `f a: 1, b: 2` → `f({a: 1, b: 2})`, and lines of `key: value` in a row → one object.
- A body on the same line: `if a then b` → `if a` with `b` on the next line, `(x) -> x * 2` → `(x) ->` with `x * 2` on the next line, and `else if` → `else` with `if` on the next line.
- A value on the line after its `=` or `:`: `x =` with `1` on the next line → `x = 1`.
- A condition or loop after its statement: `x if a` → `if a then x`, `x while a` → `while a then x`, and `f(x) for x in xs` → `for x in xs then f(x)`.
- The `...` of a splat before or after it: `f(...a)` → `f(a...)`, and `(...rest) ->` → `(rest...) ->`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` between statements: `a = 1; b = 2` → `a = 1` and `b = 2` on two lines.
