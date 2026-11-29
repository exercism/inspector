# How Rosetta differs from the original snippet extractor for Pyret

These are the Pyret-specific changes:

- **The snippet skips the `use context` line at the top of the file.** The original snippet extractor kept it. For example, the snippet for this file used to start at `use context essentials2020`, and now starts at `fun leap(year):`. The `use context` line only picks the libraries, so the snippet starts at the student's own code:
  ```pyret
  use context essentials2020
  provide: leap end
  import lists as L

  fun leap(year):
    num-modulo(year, 4) == 0
  end
  ```
- **The snippet skips every kind of `provide` statement at the top of the file**, including `provide *` and `provide-types *`. The original snippet extractor only skipped a line that starts with `provide:`. For example, the snippet for this file used to start at `provide *`, and now starts at `fun leap(year):`:
  ```pyret
  provide *
  provide-types *

  fun leap(year):
    num-modulo(year, 4) == 0
  end
  ```
- **The snippet skips the whole of a `provide:` block over several lines.** The original snippet extractor skipped only its first line. For example, the snippet for this file used to start at `  leap`, and now starts at `fun leap(year):`:
  ```pyret
  provide:
    leap
  end

  fun leap(year):
    num-modulo(year, 4) == 0
  end
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
