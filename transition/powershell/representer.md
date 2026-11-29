# How Rosetta differs from the original PowerShell representer

PowerShell had no representer of its own, so it used Basic, which splits the code into tokens and renames nothing.
These are the PowerShell-specific changes:

- **The names chosen by the student no longer matter.** Rosetta renames functions and the commands that call them, parameters and the command parameters that pass them (`-Year`), the variables assigned to or used in `foreach`, classes and their properties and methods, and enums and their members. A variable with a scope, such as `$global:total`, is renamed as one name with its scope. For example, `function Get-Leap([int]$Year) { return $Year % 4 -eq 0 }` and `function Test-Leap([int]$y) { return $y % 4 -eq 0 }` used to get different representations, and now generate the same representation. The same goes for `F -Year 1` and `F -y 1`, each calling a function with a parameter of that name.
- **The case of names and keywords no longer matters**, because PowerShell ignores it. Strings, bare words passed to a command and hash keys keep their case. For example, `Return $X.Length` and `return $x.length` now generate the same representation, and so do `Write-Host 'hi'` and `write-host 'hi'`, and `[INT]` and `[int]`. `Write-Host "Hi"` and `Write-Host "hi"` are still different.
- **Line breaks, `;` and backtick line continuations no longer matter.** For example, `$x = 1; $x` on one line and `$x = 1` and `$x` on two lines now generate the same representation.
- **`using` statements no longer matter.** This covers `using namespace`, `using module` and `using assembly`. For example, `using namespace System.Text` followed by `function F { 1 }` now generates the same representation as `function F { 1 }` on its own.
- **Strings written in different ways are the same.** A bare word passed to a command, as in `Write-Host hello`, and a bare hash key, as in `@{ a = 1 }`, count as strings too. A string that holds variables or `$(...)` keeps them. For example, `'it''s'` and `"it's"` now generate the same representation, and so do `Write-Host hello` and `Write-Host 'hello'`, and a here-string holding `hi` and `'hi'`.
- **Numbers written in different ways are the same.** For example, `1.50` and `1.5` now generate the same representation, and so do `0x1F` and `31`. An integer, a double and a decimal (`1.5d`) are still different.
- **Brackets around a command or an assignment still count**, because `(Get-Date).Year` needs them and `($x = 1)` writes out its value. Other brackets that only group no longer matter, so `($a * $b) / $c` and `$a * $b / $c` now generate the same representation.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

PowerShell's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- The case of keywords, operators and names: `IF ($X -EQ 1) { RETURN $X }` → `if ($x -eq 1) { return $x }`.
- Braces around a variable's name: `${count}` → `$count`.
- Quote style: `'it''s'` → `"it's"`, `"say ""hi"""` → `'say "hi"'`, and `@'` here-strings → `'...'`.
- A bare word as a string: `Write-Host hello` → `Write-Host 'hello'`, and `@{ a = 1 }` → `@{ 'a' = 1 }`.
- Number syntax: `1.50` → `1.5`, `1e3` → `1000.0`, `0x1F` → `31` and `10L` → `10l`.
- Empty brackets after a function's name: `function f() { }` → `function f { }`.
- Brackets that only group: `($a * $b) / $c` → `$a * $b / $c`.
- A `;` after a statement, and a backtick that continues a line: `$x = 1;` → `$x = 1`.
