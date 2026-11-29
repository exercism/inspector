Rosetta replaces `exercism/bash-analyzer` for Bash.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses reverse-string, which is the only exercise with a rule in the old analyzer. Both comments keep their keys and their type, `actionable`.

- Students no longer get ShellCheck's warnings as comments.
- Only reverse-string solutions get comments. The old analyzer checked every exercise for ShellCheck warnings and the stub's boilerplate comment.
- `bash.reverse-string.uses_rev` reads the code, so it now catches a `rev` on any branch, and misses a `rev` built at run time.

## Comments students no longer get

- No comment passes on ShellCheck's warnings. Students can run ShellCheck themselves.
  `echo $1 | rev` got `bash.shellcheck.generic` for ShellCheck's SC2086, which asks for quotes around `$1`. Now it gets only `bash.reverse-string.uses_rev`.
- Only reverse-string gets `bash.general.boilerplate_comment`. The old analyzer checked every exercise for the stub's `# *** PLEASE REMOVE THESE COMMENTS BEFORE SUBMITTING YOUR SOLUTION ***` line.
  A two-fer solution that still has that line got `bash.general.boilerplate_comment`. Now it gets no comment.

## Comments that fire differently

- `bash.reverse-string.uses_rev` reads the code and finds a `rev` command anywhere in it: in a pipe, with a herestring or inside `$(...)`. The old analyzer ran the script once with the input `input`, with a fake `rev` first on the `PATH`, so it only caught a `rev` that this run reached.
  This solution got no comment, because `input` is shorter than 1,000 characters. Now it gets `bash.reverse-string.uses_rev`:
  ```bash
  if (( ${#1} > 1000 )); then
    echo "$1" | rev
  else
    for (( i = ${#1} - 1; i >= 0; i-- )); do out+=${1:i:1}; done
    echo "$out"
  fi
  ```
- `bash.reverse-string.uses_rev` misses a `rev` whose name the script builds at run time. The old analyzer caught it, because it ran the script.
  `cmd=rev; echo "$1" | $cmd` got `bash.reverse-string.uses_rev`. Now it gets no comment.
