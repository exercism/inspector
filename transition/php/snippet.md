Rosetta replaces `exercism/snippet-extractor` for PHP.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips a `declare` statement at the top of the file.
- The snippet skips the whole of a `use` statement over several lines.
- For a namespace written with braces, the snippet leaves out the closing brace.

## What the snippet leaves out

- The snippet skips `declare` statements at the top of the file, as well as the `<?php` tag and the `namespace` and `use` statements. Snippet-extractor stopped at `declare`.
  For this file, the snippet started at `declare(strict_types=1);`. Now it starts at `function isLeap(int $year): bool`:
  ```php
  <?php

  declare(strict_types=1);

  function isLeap(int $year): bool
  {
      return $year % 4 == 0;
  }
  ```
- The snippet skips the whole of a `use` statement that goes over several lines. Snippet-extractor skipped only its first line.
  For this file, the snippet started at `    Bar,`. Now it starts at `function f() { return 1; }`:
  ```php
  <?php

  use Foo\{
      Bar,
      Baz
  };

  function f() { return 1; }
  ```
- For a namespace written with braces, the snippet shows the code inside the braces and leaves out the closing `}`. Snippet-extractor kept the closing `}`.
  For this file, the snippet ended with `}`. Now it is only `    function f() { return 1; }`:
  ```php
  <?php

  namespace App {
      use DateTime;

      function f() { return 1; }
  }
  ```
