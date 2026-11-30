# How Rosetta differs from the original Go analyzer

Rosetta analyses the three Go exercises covered by the original analyzer: two-fer, hamming and raindrops.
Every other Go exercise now gets the general comments too (see "Every other exercise" below).
The comments keep their keys and params, apart from the changes below.

The original analyzer used Go's type checker. Rosetta works out each variable's type from what the code states: its declaration, the value it was given, a conversion such as `[]rune(a)`, indexing and `range` loops. If the code doesn't show a value's type, such as a value returned by the student's own function, the check gives no comment. Several checks that used to match any name, such as `Join`, `Builder` or the word "stub", now need the real call or comment.

The original analyzer gave no types, so the website showed every comment as informative.
Now most comments are actionable. These are informative, because they give a tip the student can ignore: `go.general.custom_error_created`, `go.general.section_about_comments`, `go.two-fer.plus_used_for_concatenation`, `go.hamming.comparing_bytes`, `go.hamming.hamming_is_case_sensitive` and `go.raindrops.plus_equal_comment`.

## Comments for every exercise

### Changes

These comments are no longer given:

- `go.general.golint_not_satisfied` passed on golint's output, which students can get themselves. For example, every solution without a comment above `Distance` used to get it, with `exported function Distance should have comment or be unexported`.
- `go.general.remove_extra_function` fired on any solution with a helper function, and had no text. For example, a two-fer solution with a helper `func Join(name string) string` used to get it.
- `go.general.syntax_error` and `go.general.remove_main_function_and_correct_package_name` only fired on code that fails its tests. Students only see the analysis once their tests pass, so these never reached anyone.

### Fixes

The following comments now fire on fewer solutions:

- `go.general.taking_length_of_string_to_check_empty` now needs a value that the code shows is a string. The original analyzer also fired on `len(x) >= 1` for any `x`, such as a slice.
- `go.general.length_smaller_zero_impossible` now fires only on `len(x) <= 0` and `len(x) < 1`, either way round. The original analyzer also fired on `1 < len(name)`, which is a real check.
- `go.general.use_variable_assignment` now needs the assignment straight after the `var`. For example, `var who string`, then `fmt.Sprint()`, then `who = name` used to get the comment, and now doesn't. Code between the two may read the variable, and then they can't be joined. Its `line` param is gone, because the comment's text doesn't use it.
- `go.general.remove_extra_variable` now needs the variable to be returned in the statement after its declaration. For example, `msg := fmt.Sprintf(...)`, then `fmt.Sprint()`, then `return msg` used to get the comment, and now doesn't. Code between the two may change what the value would be, and then the variable is needed.

## Two-fer

### Changes

`go.two-fer.missing_share_with_function` and `go.two-fer.sharewith_signature_changed` are no longer given, because they only fired on code that fails its tests.

### Fixes

The following comments now fire on fewer solutions:

- `go.two-fer.strings_join_used_for_concatenation` now needs a call to `strings.Join`. The original analyzer fired on any name `Join`, such as a helper `func Join(name string) string`.
- `go.two-fer.strings_builder_used_for_concatenation` now needs a `strings.Builder`. The original analyzer fired on any name `Builder`, such as `type Builder struct{}`.
- `go.two-fer.replace_stub_comments` now needs a comment with the stub's text. The original analyzer fired whenever the word "stub" appeared, such as in `// Not a stub any more.`.
- `go.two-fer.work_with_any_provided_name` now only looks at strings in `ShareWith`. The original analyzer also looked in comments, so `// Works for Alice and Bob.` used to get it.

## Hamming

### Changes

`go.hamming.comparing_bytes` is no longer given alongside `go.hamming.rune_index_used_with_bytes`. For example, `for i := range a` with `if a[i] != b[i]` used to get both, and now gets only `go.hamming.rune_index_used_with_bytes`. Both comments warn about non-ASCII characters, so one of them is enough.

`go.hamming.missing_distance_function` and `go.hamming.distance_signature_changed` are no longer given, because they only fired on code that fails its tests.

### Fixes

The following comments now fire on more solutions:

- `go.hamming.error_msg_not_capitalized_nor_punctuated` now fires on a message that ends with `.`. The original analyzer compared the end of the string with its closing quote, so it never found the `.`. For example, `errors.New("strands differ.")` used to get no comment, and now gets this one.
- `go.hamming.rune_or_byte_to_string_conversion` now checks every `range` loop. The original analyzer only checked the first one, so a solution with an empty `for range a {}` before the real loop with `string(r) != string(b[i])` used to get no comment, and now gets this one.
- `go.hamming.mixture_of_runes_and_bytes`, `go.hamming.rune_index_used_with_bytes` and `go.hamming.comparing_bytes` now check every loop. The original analyzer only checked the first one.

The following comments now fire on fewer solutions:

- `go.hamming.use_increase_operator` now needs `x += 1`, `x = x + 1` or `x = 1 + x`. The original analyzer fired on any `+` in the first loop, such as `for i := 0; i+1 <= len(a); i++`.
- `go.hamming.extra_if_strings_empty` now needs an `if` that checks for an empty string (with `== ""` or `len(x) == 0`) and returns `0, nil`. The original analyzer fired on any `return 0, nil` in a solution with three or more `if`s, such as `if a == b { return 0, nil }`.
- `go.hamming.invert_if_for_happy_path_on_left` now only looks at the first branch of an `if` with an `==` condition. The original analyzer also looked in the `else` branch, so a loop inside `else` after `if a == b { return 0, nil }` used to get the comment.
- `go.hamming.rune_index_used_with_bytes` now needs a `range` loop's index to pick a value of a different kind, such as `rb[i]` with `rb := []rune(b)` in `for i, r := range a`. The original analyzer fired on any comparison of runes, bytes or strings in a loop over a string. For example, `if aIndex == bIndex && aValue != bValue` inside two loops over the strands used to get the comment, and now doesn't.
- `go.hamming.comparing_bytes_disguised_as_runes` now needs each converted value to be a byte. The original analyzer fired on any `rune(x[i])`, so `rune(ra[i]) != rune(rb[i])` with `ra := []rune(a)` used to get the comment, and now doesn't.

### Regressions

`go.hamming.declare_variable_when_needed_not_start_of_function` is no longer given. It needed to know where each variable is declared and used, which is more than a short check.

## Raindrops

### Changes

`go.raindrops.use_strconv_itoa` is no longer given. It fired on every solution without `strconv.Itoa`, including correct ones such as `return fmt.Sprint(number)`.
`go.raindrops.missing_entry_function` and `go.raindrops.entry_signature_changed` are no longer given either, because they only fired on code that fails its tests.

### Fixes

The following comments now fire on fewer solutions:

- `go.raindrops.string_builder_used` now needs a `strings.Builder` or a `bytes.Buffer`, and gives that type as `function`. The original analyzer fired on any name `Builder` or `Buffer`, such as `type Buffer []string`.
- `go.raindrops.remove_extra_bool` now needs a variable set to `true` or `false` in `Convert`, and then tested on its own, or with `!`, by an `if`. The original analyzer fired on any boolean, so `isPling := number%3 == 0` followed by `if isPling` used to get the comment, and now doesn't.
- `go.raindrops.plus_equal_comment` now needs `s = s + x`. The original analyzer fired on any assignment with a `+`, such as `out = "" + out + "Plong"`.
- `go.raindrops.extensive_for_loop` now needs a loop with a condition that uses `Convert`'s parameter, such as `for i := 1; i <= number; i++`. The original analyzer also fired on loops that didn't go from 3 to 7 in steps of 2.

## Every other exercise

### Changes

The original analyzer crashed on every Go exercise apart from these three, so they got no comments.
Now every other Go exercise gets the general comments: `go.general.omitted_error_message`, `go.general.fmt_errorf_without_parameter`, `go.general.custom_error_created`, `go.general.strings_compare_used`, `go.general.strings_trim_space_used`, `go.general.length_smaller_zero_impossible`, `go.general.taking_length_of_string_to_check_empty`, `go.general.use_variable_assignment` and `go.general.remove_extra_variable`.
For example, this isogram solution now gets `go.general.taking_length_of_string_to_check_empty`, with `name: word`:

```go
func IsIsogram(word string) bool {
	if len(word) == 0 {
		return true
	}
	seen := map[rune]bool{}
	for _, r := range strings.ToLower(word) {
		if seen[r] {
			return false
		}
		if r != '-' && r != ' ' {
			seen[r] = true
		}
	}
	return true
}
```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Linter output, such as `go.general.gofmt_not_used`, is removed.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
