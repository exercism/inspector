Rosetta replaces Basic, the token-based representation that Pharo Smalltalk used before, because Pharo Smalltalk had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of classes, variables, methods, parameters and temporaries chosen by the student make no difference.
- A symbol with the same name as a method gets the same placeholder as the method.
- Line breaks, extra `.` between statements and a trailing `,` in a class header make no difference.
- A symbol in quotes and the same symbol without them, and the spellings of a literal array, share a representation.
- Each number is written as its value, so `16rFF` and `255` share a representation.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are the classes and traits named in a `Class { }` or `Trait { }` header, the instance variables, class variables and class instance variables declared there, the selectors of the methods (a keyword selector such as `at:put:` is one name), the parameters and temporaries of methods, and the parameters of blocks. The names not defined by the solution keep their names, such as `Object`, `inject:into:` and `asUppercase`, and so does the class named in an `Extension { }` header. A binary selector such as `+` keeps its name, even if the solution defines a method with it.
  `TwoFer >> who: name [ ^ 'One for ', name ]` and `TwoFer >> who: aName [ ^ 'One for ', aName ]` were two representations. Now they're one.
- A symbol gets the same placeholder as a method with the same name, because Rosetta renames by text.
  `TwoFer >> move [ ^ #move ]` and `TwoFer >> go [ ^ #go ]` were two representations. Now they're one.
- Line breaks make no difference, and nor do extra `.` between statements or a `.` after the last statement.
  `who: name [ | t | t := name. ^ t ]` on one line and the same method over four lines were two representations. Now they're one.
  `self foo.. ^ 1.` and `self foo. ^ 1` were two representations. Now they're one.
- A trailing `,` in a class header or a method category makes no difference.
  `#category : #'Exercise@TwoFer',` and `#category : #'Exercise@TwoFer'` as the last line of a class header were two representations. Now they're one.
- A symbol in quotes shares a representation with the same symbol without them.
  `^ #'foo'` and `^ #foo` were two representations. Now they're one.
- In a literal array, a word shares a representation with the same word as a symbol, and a nested array shares a representation with or without its `#`.
  `^ #(foo at:put: +)` and `^ #(#foo #at:put: #+)` were two representations. Now they're one, and so are `^ #((1 2))` and `^ #(#(1 2))`.
- Each integer and each decimal is written as its value, as Pharo reads it. An integer and a float stay apart, so `1` and `1.0` stay apart. A number with an exponent and no point, such as `1e10`, and a scaled decimal, such as `1.5s2`, keep their text.
  `^ 16rFF` and `^ 255` were two representations. Now they're one, and so are `^ 1.50` and `^ 1.5`.

## Spellings that share a representation

Pharo's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Brackets that only group: `(a foo) bar` → `a foo bar`.
- Several `.` between statements, or one after the last statement: `a foo.. ^ b.` → `a foo. ^ b`.
- A trailing `,` in a class header or method category: `{ #name : #Foo, }` → `{ #name : #Foo }`.
- A symbol in quotes and the same symbol without them: `#'foo'` → `#foo`, and `#name : #'Foo'` → `#name : #Foo`.
- A word in a literal array and the same word as a symbol: `#(foo at:put: +)` → `#(#foo #at:put: #+)`.
- A nested array in a literal array, with or without its `#`: `#((1 2))` → `#(#(1 2))`.
- Number spelling: `16rFF` → `255`, `2r1010` → `10` and `1.50` → `1.5`.
