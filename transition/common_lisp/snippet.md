# How Rosetta differs from the original snippet extractor for Common Lisp

These are the Common Lisp-specific changes:

- **The snippet skips the `defpackage` and `in-package` forms at the top of the file.** The original snippet extractor kept them. Now the snippet starts at the student's first other form, such as `(defun leap-year-p (year)`. These forms are almost the same in every solution, so the snippet now uses its lines for the solution's own code.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
