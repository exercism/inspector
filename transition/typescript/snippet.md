# How Rosetta differs from the original snippet extractor for TypeScript

These are the TypeScript-specific changes:

- **The snippet skips the whole of an import at the top of the file, however many lines it spans.** The original snippet extractor dropped only the line that started with `import`, and showed the names and the closing brace. For example, the snippet for this file used to start with `  sum,`, `  product,` and `}`, and now starts at `export const total`:
  ```typescript
  import {
    sum,
    product,
  } from './math';

  export const total = (xs: number[]): number => sum(xs);
  ```
- **The snippet keeps every line of code in full, including a line with the word `from`, `as` or `import`.** The original snippet extractor cut a line at one of those words when the word stood on its own, because its rules for imports applied anywhere in a line. For example, the snippet for this file used to show `let` and `const` on the second and third lines, and now shows the whole file:
  ```typescript
  export const range = (start: number, end: number): number[] => {
    let from = start;
    const as = 1;
    return [from, as, end];
  };
  ```
- **The snippet keeps a `//` inside a string**, because only a real comment is removed. The original snippet extractor removed everything after `//`, wherever it was. For example, the snippet for this line used to show `const url: string = 'https:`, and now shows the whole line:
  ```typescript
  const url: string = 'https://example.com';
  ```
- **The snippet skips only the imports at the top of the file, up to the first other statement.** The original snippet extractor dropped every line that started with `import`, wherever it was. For example, the snippet for this file used to leave out `import fs from 'fs';`, and now shows it:
  ```typescript
  'use strict';
  import fs from 'fs';

  export const x = 1;
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
