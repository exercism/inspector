Rosetta replaces Basic, the token-based representation that CoffeeScript used before, because CoffeeScript had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- Line breaks, indentation, trailing commas and `;` make no difference.
- The operator and boolean words share a representation with their symbols, such as `and` and `&&`, or `yes` and `true`.
- `@` and `this`, and `::` and `.prototype.`, share a representation.
- Calls and objects without brackets share a representation with the bracketed forms.
- A condition or loop written after its statement shares a representation with the block form.
- An assignment that only loads a module, such as `Leap = require './leap'`, counts as an import.

## Solutions that now share a representation

- Line breaks, indentation, trailing commas and `;` between statements make no difference.
  `f = (x) -> x * 2` and the same function with `x * 2` on the next line were two representations. Now they're one.
- The operator words and boolean words share a representation with their symbols and values.
  `a and b` and `a && b` were two representations. Now they're one. So were `yes` and `true`.
- `@` shares a representation with `this`, and `::` with `.prototype.`.
  `@count` and `this.count` were two representations. Now they're one. So were `Array::sum = -> 1` and `Array.prototype.sum = -> 1`.
- A call without brackets, and an object without braces, share a representation with the bracketed forms.
  `g x, y` and `g(x, y)` were two representations. Now they're one. So were `g a: 1, b: 2` and `g({a: 1, b: 2})`.
- A condition or loop after its statement shares a representation with the block form. `unless` and `until` stay apart from `if` and `while`.
  `g() if a` and `if a then g()` were two representations. Now they're one.
- The `...` of a splat can go before or after it.
  `g(...a)` and `g(a...)` were two representations. Now they're one.
- An assignment that only loads a module makes no difference, like any other import.
  `Leap = require './leap'` followed by `f = -> 1`, and `f = -> 1` on its own, were two representations. Now they're one.

## Spellings that share a representation

CoffeeScript's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, `'''you'''` → `"you"`, and `"""you"""` → `"you"`.
- An escape and the character it stands for: `"A"` → `"A"`, and `'it\'s'` → `"it's"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0o17` → `15`, `0b11` → `3`, `.5` → `0.5`, `1.0` → `1` and `1e3` → `1000`.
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
