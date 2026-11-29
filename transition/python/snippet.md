# How Rosetta differs from the original snippet extractor for Python

These are the Python-specific changes:

- **The snippet skips the whole of an import over several lines.** The original snippet extractor skipped only the line that starts with `from` or `import`. For example, the snippet for this file used to start at `    floor,`, and now starts at `def two_fer(name="you"):`:
  ```python
  from math import (
      floor,
      ceil,
  )

  def two_fer(name="you"):
      return f"One for {name}, one for me."
  ```
- **The snippet keeps an import that comes after other code.** The snippet only skips the imports at the top of the file. The original snippet extractor left out every line that starts with `import` or `from`, wherever it was. For example, the snippet for this file used to leave out `import os`, and now shows it:
  ```python
  import math
  X = 1
  import os

  def f():
      return 1
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
