Rosetta replaces Basic, the token-based representation that PowerShell used before, because PowerShell had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language.

- The names of functions, parameters, variables, classes and enums chosen by the student make no difference.
- The case of names and keywords makes no difference, because PowerShell ignores it.
- Line breaks, `;` and backtick line continuations make no difference.
- A bare word passed to a command, and a bare hash key, share a representation with the same string in quotes.
- `using` statements make no difference.

## Solutions that now share a representation

- The names defined by the solution make no difference. These are functions and the commands that call them, parameters and the command parameters that pass them (`-Year`), the variables assigned to or used in `foreach`, classes and their properties and methods, and enums and their members. A variable with a scope, such as `$global:total`, is renamed as one name with its scope.
  `function Get-Leap([int]$Year) { return $Year % 4 -eq 0 }` and `function Test-Leap([int]$y) { return $y % 4 -eq 0 }` were two representations. Now they're one.
  `F -Year 1` and `F -y 1`, each calling a function with a parameter of that name, were two representations. Now they're one.
- The case of names and keywords makes no difference, because PowerShell ignores it. Strings, bare words passed to a command and hash keys keep their case.
  `Return $X.Length` and `return $x.length` were two representations. Now they're one, and so are `Write-Host 'hi'` and `write-host 'hi'`, and `[INT]` and `[int]`. `Write-Host "Hi"` and `Write-Host "hi"` are still two.
- Line breaks, a `;` after a statement and a backtick that continues a line make no difference.
  `$x = 1; $x` on one line and `$x = 1` and `$x` on two lines were two representations. Now they're one.
- `using namespace`, `using module` and `using assembly` make no difference, as imports.
  `using namespace System.Text` followed by `function F { 1 }`, and `function F { 1 }` on its own, were two representations. Now they're one.
- Each string is written as its value. A bare word passed to a command, as in `Write-Host hello`, and a bare hash key, as in `@{ a = 1 }`, are strings too. A string that holds variables or `$(...)` keeps them, with the text between them written as values.
  `'it''s'` and `"it's"` were two representations. Now they're one, and so are `Write-Host hello` and `Write-Host 'hello'`, and a here-string holding `hi` and `'hi'`.
- Each number is written as its value. An integer, a double and a decimal (`1.5d`) stay apart.
  `1.50` and `1.5` were two representations. Now they're one, and so are `0x1F` and `31`.
- Brackets that only group make no difference. Brackets around a command or an assignment stay, because `(Get-Date).Year` needs them and `($x = 1)` writes out its value.
  `($a * $b) / $c` and `$a * $b / $c` were two representations. Now they're one.

## Spellings that share a representation

PowerShell's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- The case of keywords, operators and names: `IF ($X -EQ 1) { RETURN $X }` → `if ($x -eq 1) { return $x }`.
- Braces around a variable's name: `${count}` → `$count`.
- Quote style: `'it''s'` → `"it's"`, `"say ""hi"""` → `'say "hi"'`, and `@'` here-strings → `'...'`.
- A bare word as a string: `Write-Host hello` → `Write-Host 'hello'`, and `@{ a = 1 }` → `@{ 'a' = 1 }`.
- Number spelling: `1.50` → `1.5`, `1e3` → `1000.0`, `0x1F` → `31` and `10L` → `10l`.
- Empty brackets after a function's name: `function f() { }` → `function f { }`.
- Brackets that only group: `($a * $b) / $c` → `$a * $b / $c`.
- A `;` after a statement, and a backtick that continues a line: `$x = 1;` → `$x = 1`.
