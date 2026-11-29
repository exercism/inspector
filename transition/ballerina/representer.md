Rosetta replaces Basic, the token-based representation that Ballerina used before, because Ballerina had no representer of its own.
[The README](../README.md#representer) lists the differences that apply to every language, apart from the three listed under "What stays the same as Basic" below.

- The names of functions, types, variables and parameters chosen by the student make no difference.
- Line breaks and indentation make no difference.
- A `'` before a name, and the spelling of a float without a type suffix, make no difference.
- Brackets that only group, escapes in strings and the spelling of an integer still make a difference.

## Solutions that now share a representation

- The names of the functions, types, variables and parameters defined by the solution make no difference. The fields of a record keep their names, because they are names in the data that the code reads and writes, and so do the names of a resource function, because they are part of its URL and HTTP method.
  `function add(int x)` with `int total = x + 1; return total;`, and `function plus(int y)` with `int sum = y + 1; return sum;`, were two representations. Now they're one.
- Line breaks and indentation make no difference.
  A function written over three lines and the same function on one line were two representations. Now they're one.
- A `'` before a name makes no difference, because the quote only lets a name be a keyword.
  `io:'println(1);` and `io:println(1);` were two representations. Now they're one.
- A float without a type suffix is written as its value.
  `return 1.50;` and `return 1.5;` were two representations. Now they're one. So were `return 1e3;` and `return 1000.0;`.

## What stays the same as Basic

Ballerina's grammar only splits the code into tokens, so Rosetta can't tell which brackets only group, and reads only the floats.

- Brackets that only group still make a difference.
  `return (1 + 2);` and `return 1 + 2;` are still two representations.
- An escape in a string still makes a difference.
  `"a\tb"` and the same string with a real tab are still two representations.
- The spelling of an integer still makes a difference.
  `return 0x1F;` and `return 31;` are still two representations.

## Spellings that share a representation

Ballerina's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- A `'` before a name: `io:'println(1)` → `io:println(1)`.
- The spelling of a float without a type suffix: `1.50` → `1.5`, and `1e3` → `1000.0`.
