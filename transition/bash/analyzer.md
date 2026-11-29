# How Rosetta differs from the original Bash analyzer

Rosetta analyses one Bash exercise, reverse-string, which is the only exercise with a rule in the original analyzer.
Its two comments keep their keys and their type, `actionable`.
Every other exercise gets `bash.general.boilerplate_comment`, as it did with the original analyzer. For example, a two-fer solution that still has the stub's `# *** PLEASE REMOVE THESE COMMENTS BEFORE SUBMITTING YOUR SOLUTION ***` line gets this comment.

## Every exercise

### Changes

There is one comment that students no longer get:

- `bash.shellcheck.generic` is gone, because students can run ShellCheck themselves. For example, `echo $1 | rev` used to get it for ShellCheck's SC2086, which asks for quotes around `$1`. Now it gets only `bash.reverse-string.uses_rev`.

## Reverse-string

### Fixes

`bash.reverse-string.uses_rev` now reads the code, and finds a `rev` command anywhere in it: in a pipe, with a herestring or inside `$(...)`. The original analyzer ran the script once with the input `input`, with a fake `rev` first on the `PATH`, so it only caught a `rev` reached by that run.

This means it now fires on more solutions. For example, this solution used to get no comment, because `input` is shorter than 1,000 characters, and now gets `bash.reverse-string.uses_rev`:

```bash
if (( ${#1} > 1000 )); then
  echo "$1" | rev
else
  for (( i = ${#1} - 1; i >= 0; i-- )); do out+=${1:i:1}; done
  echo "$out"
fi
```

### Regressions

`bash.reverse-string.uses_rev` also fires on fewer solutions, because it misses a `rev` if the script builds its name at run time. The original analyzer caught that, because it ran the script. For example, `cmd=rev; echo "$1" | $cmd` used to get `bash.reverse-string.uses_rev`, and now gets no comment.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- Linter output is no longer passed on.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
