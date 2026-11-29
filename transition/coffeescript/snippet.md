Rosetta replaces `exercism/snippet-extractor` for CoffeeScript.
[The README](../README.md#snippet) lists the differences that apply to every language.

- CoffeeScript's snippet has only the README's differences. Snippet-extractor had no rules for CoffeeScript, so it kept `#` comments and `###` block comments. Now the snippet leaves out both.
