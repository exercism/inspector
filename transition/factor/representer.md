# How Rosetta differs from the original Factor representer

Factor had no representer of its own, so the track used Basic, which splits the code into tokens and renames nothing.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the Factor-specific changes from Basic:

- **A library word with the same name as a stack-effect name is renamed too.** We rename the names in stack effects wherever they appear, so `?` in `( year -- ? )` also renames the word `?` in the body. Basic also gave such definitions different representations, because it renamed nothing. For example, these two definitions differ only in the name of their output, and get different representations, because the `?` in the first one's `400 4 ?` becomes a placeholder:
  ```factor
  : leap-year? ( year -- ? ) dup 100 divisor? 400 4 ? divisor? ;
  : leap-year? ( year -- leap? ) dup 100 divisor? 400 4 ? divisor? ;
  ```
- **Names defined by `TUPLE:`, `CONSTANT:`, `SYMBOL:`, `GENERIC:` and `M:` keep their names**, because the grammar reads these declarations as plain words. We rename the names defined with `:`, `::` and `:>`. For example, `CONSTANT: answer 42` and `CONSTANT: the-answer 42`, each used by the same word, still get different representations. Basic kept these names too.
- **The vocabulary name in `IN:` keeps its name.** For example, `IN: leap` stays `IN: leap`. Every solution uses the vocabulary name loaded by the exercise's tests, so this name is the same in every solution.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number spelling and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Factor's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- Number spelling: `1,000` → `1000`, `1_000` → `1000`, `0x1F` → `31`, `1.50` → `1.5` and `1e3` → `1000.0`.
