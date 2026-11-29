Rosetta replaces `exercism/snippet-extractor` for Common Lisp.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips the `defpackage` and `in-package` forms at the top of the file, so it starts at the student's first other form, such as `(defun leap-year-p (year)`. Snippet-extractor kept them.
