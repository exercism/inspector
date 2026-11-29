# How Rosetta differs from the original Pharo representer

Pharo had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the Pharo-specific changes:

- **The names chosen by the student no longer matter.** Rosetta renames the classes and traits named in a `Class { }` or `Trait { }` header, the variables declared there, the selectors of the methods (a keyword selector such as `at:put:` is one name), and the parameters and temporaries of methods and blocks. Names not defined by the solution keep their names, such as `Object`, `inject:into:` and `asUppercase`, and so do the class named in an `Extension { }` header and binary selectors such as `+`. For example, `TwoFer >> who: name [ ^ 'One for ', name ]` and `TwoFer >> who: aName [ ^ 'One for ', aName ]` used to get different representations, and now generate the same representation.
- **A symbol gets the same placeholder as a method with the same name.** For example, `TwoFer >> move [ ^ #move ]` and `TwoFer >> go [ ^ #go ]` now generate the same representation. A symbol names a method or a class, as in `perform: #move`, so it gets the placeholder of the name it refers to.
- **Line breaks and extra `.` between statements no longer matter.** For example, `who: name [ | t | t := name. ^ t ]` on one line and the same method over four lines now generate the same representation, and so do `self foo.. ^ 1.` and `self foo. ^ 1`.
- **A trailing `,` in a class header or method category no longer matters.** For example, a class header that ends with `#category : #'Exercise@TwoFer',` now generates the same representation as one that ends with `#category : #'Exercise@TwoFer'`.
- **A symbol in quotes is the same as the symbol without them.** For example, `^ #'foo'` and `^ #foo` now generate the same representation.
- **Syntactic sugar in a literal array makes no difference.** A word in a literal array is the same as the word as a symbol, and a nested array is the same with or without its `#`. For example, `^ #(foo at:put: +)` and `^ #(#foo #at:put: #+)` now generate the same representation, and so do `^ #((1 2))` and `^ #(#(1 2))`.
- **Numbers written in different ways are the same.** For example, `^ 16rFF` and `^ 255` now generate the same representation, and so do `^ 1.50` and `^ 1.5`. `1` and `1.0` are still different. A number with an exponent and no point, such as `1e10`, and a scaled decimal, such as `1.5s2`, keep their text.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Pharo's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Brackets that only group: `(a foo) bar` → `a foo bar`.
- Several `.` between statements, or one after the last statement: `a foo.. ^ b.` → `a foo. ^ b`.
- A trailing `,` in a class header or method category: `{ #name : #Foo, }` → `{ #name : #Foo }`.
- A symbol in quotes and the same symbol without them: `#'foo'` → `#foo`, and `#name : #'Foo'` → `#name : #Foo`.
- A word in a literal array and the same word as a symbol: `#(foo at:put: +)` → `#(#foo #at:put: #+)`.
- A nested array in a literal array, with or without its `#`: `#((1 2))` → `#(#(1 2))`.
- Number syntax: `16rFF` → `255`, `2r1010` → `10` and `1.50` → `1.5`.
