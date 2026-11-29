Rosetta replaces `exercism/snippet-extractor` for JavaScript.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the whole of an import that spans several lines. Snippet-extractor dropped only its first line.
- The snippet keeps a line with the word `from`, `as` or `import` in its code. Snippet-extractor cut the line at that word.
- The snippet keeps a `//` inside a string. Snippet-extractor cut the line at the `//`.
- The snippet skips only the imports at the top of the file, so an import below other code, such as `'use strict';`, stays. Snippet-extractor dropped every line that started with `import`.

## What the snippet leaves out

- The snippet skips the whole of an import at the top of the file, however many lines it spans. Snippet-extractor dropped only the line that started with `import`, and showed the names and the closing brace.
  For this file, the snippet started with `  sum,`, `  product,` and `}`. Now it starts at `export const total`:
  ```javascript
  import {
    sum,
    product,
  } from './math';

  export const total = (xs) => sum(xs);
  ```

## What the snippet keeps

- The snippet keeps every line of code in full. Snippet-extractor cut a line at the word `from`, `as` or `import` when the word stood on its own, because its rules for imports applied anywhere in a line.
  For this file, the snippet showed `let` and `const` on the second and third lines. Now it shows the whole file:
  ```javascript
  export const range = (start, end) => {
    let from = start;
    const as = 'x';
    return [from, as, end];
  };
  ```
- The snippet keeps a `//` inside a string, because only a real comment is removed. Snippet-extractor removed everything after `//`, wherever it was.
  For this line, the snippet showed `const url = 'https:`. Now it shows the whole line:
  ```javascript
  const url = 'https://example.com';
  ```
- The snippet skips the imports at the top of the file, up to the first other statement. Snippet-extractor dropped every line that started with `import`, wherever it was.
  For this file, the snippet left out `import fs from 'fs';`. Now it shows it:
  ```javascript
  'use strict';
  import fs from 'fs';

  export const x = 1;
  ```
