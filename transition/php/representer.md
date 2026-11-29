# How Rosetta differs from the original PHP representer

These are the PHP-specific changes:

- **Methods and classes not defined by the solution keep their names.** The original representer replaced the name of every method called and every class created with `new`, including PHP's own. For example, `return $d->format('Y');` and `return $d->modify('Y');` used to generate the same representation, and now don't. The same goes for `new DateTime()` and `new DateTimeImmutable()`. These call different methods and classes, so the code does something different.
- **Methods and classes not defined by the solution also keep their spelling**, although PHP ignores their case. For example, `$d->Format('Y')` and `$d->format('Y')` used to generate the same representation, and now don't. PHP treats these as the same method, so they could generate the same representation. Rosetta doesn't fold their case yet, which is a gap we could close.
- **`$this` and the superglobals keep their names.** Rosetta renames each variable set by the solution: by assignment, as a parameter, in a loop, `catch`, `global`, `static` or a closure's `use`, or by passing it to a function. The original representer renamed every variable, including `$this` and superglobals such as `$_GET`. For example, `return $this->x;` and `return $self->x;` inside a method used to generate the same representation, and now don't. `$this` is the object that the method runs on, and `$self` is an ordinary variable. A variable that is only ever read keeps its name too, which only happens in code that would warn when it runs.
- **Numbers written in a different base are the same.** The original representer kept the base. For example, `return 0x10;` and `return 16;` now generate the same representation.
- **An escape for a byte above 127 keeps its text.** The original representer read it as a byte. For example, `return "\xFF";` and `return "\377";` used to generate the same representation, and now don't. A byte above 127 isn't a character on its own, so Rosetta can't write it as text.
- **A solution with a syntax error now gets Basic's representation**, which drops comments and formatting. The original representer gave it the solution's code unchanged. A file without a `<?php` tag holds no PHP code, so it gets Basic's representation too. For example, `function f() { return 1; }` with no `<?php` tag above it now gets a representation that starts `basic`.
- **A function's name gets one placeholder within each file.** PHP ignores the case of function, method and class names. Rosetta gives every spelling of a name defined in a file one placeholder, and writes a function not defined by the file in lower case. The original representer did this across all the files. So in a solution with several files, if a function is defined in one file and called from another, the call will get its placeholder when the name is all lower case, and keep its name otherwise. No golden solution is affected, and [suggestions.md](./suggestions.md) proposes doing this across all the files.
- **The mapping writes each variable with its `$`**, as in `$year`, so that a variable and a function with the same name stay two names.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

PHP's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, and `'it\'s'` → `"it's"`.
- A heredoc or nowdoc and the same string in quotes: `<<<END` with the line `you` → `"you"`, and `<<<'END'` with the line `you` → `'you'`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\101"` → `"A"` and `"\u{41}"` → `"A"`.
- Braces around a variable in a string: `"a${a}"` → `"a$a"`, and `"a{$a}"` → `"a$a"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0o17` → `15`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `($a * $b) + $c` → `$a * $b + $c`.
- The two ways to write an array: `array(1, 2)` → `[1, 2]`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`, and `g($a, $b,)` → `g($a, $b)`.
- An empty statement: `return 1;;` → `return 1;`.
- Braces around the body of `if`, `else` and loops: `if ($a) return 1;` → `if ($a) { return 1; }`.
- A `\` before a global function or class name: `\strlen($a)` → `strlen($a)`, and `new \DateTime()` → `new DateTime()`.
- Empty brackets after `new`: `new DateTime` → `new DateTime()`.
- The case of a function name: `STRLEN($a)` → `strlen($a)`.
- The ways to end the program: `exit;` → `exit();`, and `die("x");` → `exit("x");`.
- The other names of a cast: `(integer)` → `(int)`, `(boolean)` → `(bool)` and `(DOUBLE)` → `(float)`.

Rosetta and the old representer also give one representation to some code that PHP's parser reads differently, because the code works the same way:

- A function alias and its main name: `sizeof($a)` → `count($a)`.
- A method's visibility and `final`: `private function g()` → `public function g()`.
- A string with code in it and the matching concatenation: `"a $a"` → `'a ' . $a`, and `'a' . 'b'` → `'ab'`.
- The type of a class constant: `const int X = 1;` → `const X = 1;`.
