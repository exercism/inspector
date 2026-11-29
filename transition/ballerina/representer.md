# How Rosetta differs from the original Ballerina representer

Ballerina had no representer of its own, so it used Basic, the token-based representation.
These are the Ballerina-specific changes from Basic:

- **The names of the functions, types, variables and parameters defined by the solution no longer matter.** For example, `function add(int x)` with `int total = x + 1; return total;`, and `function plus(int y)` with `int sum = y + 1; return sum;`, used to get different representations, and now generate the same representation. The fields of a record keep their names, because they are names in the data read and written by the code. The names of a resource function keep their names too, because they are part of its URL and HTTP method.
- **Line breaks and indentation no longer matter.** For example, a function written over three lines and the same function on one line now generate the same representation.
- **A `'` before a name no longer matters**, because the quote only lets a name be a keyword. For example, `io:'println(1);` and `io:println(1);` now generate the same representation.
- **A float without a type suffix is written as its value.** For example, `return 1.50;` and `return 1.5;` now generate the same representation, and so do `return 1e3;` and `return 1000.0;`. Ballerina reads both as the same value.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

Three of the README's global changes don't apply to Ballerina. Ballerina's grammar only splits the code into tokens, so Rosetta can't tell which brackets only group, and reads only the floats:

- **Brackets that only group still make a difference.** For example, `return (1 + 2);` and `return 1 + 2;` still get different representations.
- **An escape in a string still makes a difference.** For example, `"a\tb"` and the same string with a real tab still get different representations.
- **The spelling of an integer still makes a difference.** For example, `return 0x1F;` and `return 31;` still get different representations.

## Syntactic sugar that generates the same representation

Ballerina's parser reads each of these pairs as the same program, so Rosetta gives them one representation.

- A `'` before a name: `io:'println(1)` → `io:println(1)`.
- The spelling of a float without a type suffix: `1.50` → `1.5`, and `1e3` → `1000.0`.
