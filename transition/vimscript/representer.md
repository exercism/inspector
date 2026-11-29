# How Rosetta differs from the original Vim script representer

Vim script had no representer of its own, so it used Basic, the token-based representation.
These are the Vim script-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are functions, parameters and variables, and every dictionary member that the solution assigns to or defines a function on, such as `self.count` and `s:stack.Push`. Vim's own variables, such as `v:val`, keep their names. For example, `let total = a:a` followed by `return total`, and `let sum = a:a` followed by `return sum`, used to get different representations, and now generate the same representation.
- **A scope that Vim would give anyway no longer matters.** These are `l:` inside a function, `g:` outside functions, and `g:` on the name of a function that is defined or called. For example, `let l:total = 0` and `let total = 0` inside a function now generate the same representation. Every other scope stays, so `s:x`, `a:x` and `x` get different representations. `l:` also stays on the names that Vim keeps for its own variables (`count`, `errmsg`, `shell_error`, `this_session` and `version`), so `let l:count = 1` and `let count = 1` get different representations.
- **Line breaks, line continuations, `|` between commands and abbreviated commands no longer matter.** For example, `if a:a | return 1 | endif` on one line, and the same three commands on three lines, now generate the same representation. So do `fun! F()` and `function! F()`, and `endf` and `endfunction`.
- **Every string is written as its value.** For example, `let x = 'it''s'` and `let x = "it's"` now generate the same representation.
- **Every number is written as its value.** For example, `0x1F`, `037` and `31` now generate the same representation, and so do `1.5e3` and `1500.0`. `1` and `1.0` get different representations, because Vim reads one as a number and the other as a float.
- **`.` and `..` are the same operator**, because Vim reads them the same way. For example, `a . b` and `a .. b` now generate the same representation, and so do `let s .= t` and `let s ..= t`. The grammar reads a dot with spaces around it as a dictionary member, and Rosetta reads it as joining two strings, as Vim does. A dot with no spaces, as in `d.key`, stays a member.
- **`source` and `runtime` count as imports.** For example, `source foo.vim` followed by `let x = 1`, and `let x = 1` on its own, now generate the same representation.
- **Vim9 script still gets Basic's representation**, because the grammar reads Vim9 script's declarations and types as plain words. This applies to a file that starts with `vim9script` or defines a function with `def`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Vim's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- Quote style: `'you'` → `"you"`, and `'it''s'` → `"it's"`.
- An escape in a double-quoted string and the character it stands for: `"a\tb"` → a string with a tab, and `"say \"hi\""` → `'say "hi"'`.
- Number syntax: `0x1F` → `31`, `0b11` → `3`, `017` → `15` and `1.5e3` → `1500.0`.
- A sign written on a number and the same sign as an operator: `-1` → `- 1`.
- Brackets that only group: `(a && b) || c` → `a && b || c`.
- Joining strings with one dot or two: `a . b` → `a .. b`, and `let s .= t` → `let s ..= t`.
- An abbreviated command: `fun! F()` → `function! F()`, `retu x` → `return x` and `endf` → `endfunction`.
- Commands on one line: `if x | return 1 | endif` → `if x`, `return 1` and `endif` on three lines.
- A line continuation: `let y = x +` with `\ 2` on the next line → `let y = x + 2`.
- A literal dictionary: `#{name: 1}` → `{'name': 1}`.
- The local scope inside a function: `let l:total = 0` → `let total = 0`.
- The global scope outside functions: `let g:limit = 10` → `let limit = 10`.
- The global scope on a function's name: `function! g:Response()` → `function! Response()`, and `call g:Response()` → `call Response()`.
