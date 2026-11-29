# How Rosetta differs from the original snippet extractor for PHP

These are the PHP-specific changes:

- **The snippet skips a `declare` statement at the top of the file**, as well as the `<?php` tag and the `namespace` and `use` statements. The original snippet extractor stopped at `declare`. For example, the snippet for this file used to start at `declare(strict_types=1);`, and now starts at `function isLeap(int $year): bool`. Like the `namespace` and `use` lines, `declare` only sets up the file, so the snippet starts at the student's own code:
  ```php
  <?php

  declare(strict_types=1);

  function isLeap(int $year): bool
  {
      return $year % 4 == 0;
  }
  ```
- **The snippet skips the whole of a `use` statement over several lines.** The original snippet extractor skipped only its first line. For example, the snippet for this file used to start at `    Bar,`, and now starts at `function f() { return 1; }`:
  ```php
  <?php

  use Foo\{
      Bar,
      Baz
  };

  function f() { return 1; }
  ```
- **For a namespace written with braces, the snippet leaves out the closing `}`.** The original snippet extractor kept it. For example, the snippet for this file used to end with `}`, and now is only `    function f() { return 1; }`. The snippet already skips the `namespace App {` line, so the `}` that closes it would stand on its own:
  ```php
  <?php

  namespace App {
      use DateTime;

      function f() { return 1; }
  }
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
