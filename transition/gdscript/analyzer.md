Rosetta replaces `exercism/gdscript-analyzer` for GDScript.
[The README](../README.md#analyzer) lists the differences that apply to every language.

- Students no longer get gdlint's findings as comments.
- Rosetta has no GDScript analysis, so the analysis gives the error `not_supported`.

## Comments students no longer get

- No comment passes on gdlint's findings. The old analyzer ran gdlint on each solution file and gave one `gdscript.gdlint.finding` comment for each problem it reported, such as a name in the wrong case or an `else` after a `return`.
  `func Foo():` got `gdscript.gdlint.finding` with the description `Function name "Foo" is not valid`. Now it gets no comment.
  This function got two `gdscript.gdlint.finding` comments, `Unnecessary "elif" after "return"` and `Unnecessary "else" after "return"`. Now it gets none:
  ```gdscript
  func foo(a):
  	if a == 1:
  		return "One"
  	elif a == 2:
  		return "Two"
  	else:
  		return "Three"
  ```
