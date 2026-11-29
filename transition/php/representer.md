Rosetta replaces `exercism/php-representer` for PHP.
[The README](../README.md#representer) lists the differences that apply to every language.

- The methods and classes not defined by the solution, such as `format` and `DateTime`, keep their names.
- `$this`, the superglobals and the variables that are only ever read keep their names.
- Numbers written in another base now share a representation with their value.
- A function's name gets one placeholder within each file, where the old representer used one across all the files.
- `"\xFF"` and `"\377"` no longer merge.

## Solutions that now share a representation

- Each number is written as its value. The old representer kept the base a number was written in.
  `return 0x10;` and `return 16;` were two representations. Now they're one.

## Solutions that no longer share a representation

- A method or class not defined by the solution keeps its name. The old representer replaced the name of every method called and every class created with `new`, including PHP's own.
  `return $d->format('Y');` and `return $d->modify('Y');` were one representation. Now they're two.
  `return new DateTime();` and `return new DateTimeImmutable();` were one representation. Now they're two.
- A method or class not defined by the solution also keeps its spelling, although PHP ignores its case.
  `$d->Format('Y')` and `$d->format('Y')` were one representation. Now they're two.
- `$this` and the superglobals, such as `$_GET`, keep their names. Rosetta renames each variable set by the solution: by assignment, as a parameter, in a loop, `catch`, `global`, `static` or a closure's `use`, or by passing it to a function. A variable that is only ever read keeps its name too, which only happens in code that would warn when it runs. The old representer renamed every variable.
  `return $this->x;` and `return $self->x;` inside a method were one representation. Now they're two.
- An escape for a byte above 127 keeps its text. The old representer read it as a byte.
  `return "\xFF";` and `return "\377";` were one representation. Now they're two.

## Solutions that now get a representation

- A solution with a syntax error gets Basic's representation, which only drops comments and formatting. The old representer gave it the solution's code unchanged. A file without a `<?php` tag holds no PHP code, so it gets Basic's representation too.
  `function f() { return 1; }` with no `<?php` tag above it now gets a representation that starts `basic`.

## Other changes

- The mapping writes each variable with its `$`, as in `$year`, so that a variable and a function with the same name stay two names.
- PHP ignores the case of function, method and class names. Rosetta gives every spelling of a name defined in a file one placeholder, with the spelling used most often in the mapping, and writes a function not defined by the file in lower case. The old representer did this across all the files. In a solution with several files, a function defined in one file and called from another will get its placeholder at the call only if its name is all lower case. No golden solution is affected.

## Spellings that share a representation

PHP's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, and `'it\'s'` → `"it's"`.
- A heredoc or nowdoc and the same string in quotes: `<<<END` with the line `you` → `"you"`, and `<<<'END'` with the line `you` → `'you'`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\101"` → `"A"` and `"\u{41}"` → `"A"`.
- Braces around a variable in a string: `"a${a}"` → `"a$a"`, and `"a{$a}"` → `"a$a"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0o17` → `15`, `0b101` → `5`, `1.50` → `1.5` and `1e3` → `1000.0`.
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
