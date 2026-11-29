Rosetta replaces Basic for Factor, because Factor had no representer of its own. Basic splits the code into tokens and renames nothing.
[The README](../README.md#representer) lists the differences that apply to every language.
[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

- Number spellings such as `1,000` and `1000` make no difference.
- A library word with the same name as a stack-effect name, such as `?`, is renamed too.
- The names defined by `TUPLE:`, `CONSTANT:` and the other declarations keep their names.

## Solutions that no longer share a representation

- A name in a stack effect is renamed wherever it appears, including where the solution uses a library word with the same name. So `?` in `( year -- ? )` also renames the word `?` in the body.
  These two definitions differ only in the name of the output, and now get two representations, because the first one's `?` in `400 4 ?` becomes a placeholder:
  ```factor
  : leap-year? ( year -- ? ) dup 100 divisor? 400 4 ? divisor? ;
  : leap-year? ( year -- leap? ) dup 100 divisor? 400 4 ? divisor? ;
  ```

## Other changes

- The names defined by `TUPLE:`, `CONSTANT:`, `SYMBOL:`, `GENERIC:` and `M:` keep their names, because the grammar reads these declarations as plain words. The names defined with `:`, `::` and `:>` are renamed.
  `CONSTANT: answer 42` and `CONSTANT: the-answer 42`, each used by `: f ( -- n ) ... ;`, still get two representations.
- The vocabulary name in `IN:` keeps its name.
  `IN: leap` stays `IN: leap`.

## Spellings that share a representation

Factor's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- Number spelling: `1,000` → `1000`, `1_000` → `1000`, `0x1F` → `31`, `1.50` → `1.5` and `1e3` → `1000.0`.
