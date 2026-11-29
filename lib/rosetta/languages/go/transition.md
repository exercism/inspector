# Go's transition

This file says how the Go outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old Go representer (`exercism/go-representer`), which parsed the solution with go/ast, rewrote it, and printed it as Go code.
It differs from the old representer in the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and in these ways:

- **Names.** The engine renames every name the solution defines, wherever it appears. The old representer renamed every name apart from Go's built-in names, the names of imported packages and their members, and a type written as the type of a parameter or field (`sound sound`). So a type now gets the same placeholder everywhere.
- **Imports.** The old representer kept every import. Rosetta drops them, apart from an import of `_` (`import _ "embed"`), which runs the package's code.
- **Spellings.** The old representer printed strings, numbers and brackets as they were written. Rosetta writes each string and number as its value, so `"a"` and `` `a` `` are the same, and so are `0x1F` and `31`. It also drops brackets that only group, and the package clause.
- **Order.** The old representer sorted the declarations at the top of the file by kind, and then by their length in the source, which depends on formatting. Rosetta sorts them by their code, with the renamed names left out. Either way, two solutions that only order their declarations differently get the same representation.
- **Groups.** A group of types or variables at the top of the file (`type ( A int; B string )`) becomes one declaration for each. The old representer kept the group. A group of constants stays whole, because `iota` depends on it.
- **Local variables.** Rosetta and the old representer both write a `var` inside a function as a `:=`. The old representer wrote the zero value of every type other than `int` and `string` as `T(0)`, so `var a bool` became `a := bool(0)`. It wrote the zero value of a slice, map, pointer or package type as the same text, so `var xs []int` and `var m map[string]bool` got the same representation. Rosetta writes `false`, `0.0` and `0i` for `bool`, `float64` and `complex128`, and `T{}` for a struct or array type defined in the file or a standard library type such as `strings.Builder`. It keeps the `var` for any other type, and when `var a, b = 1, a` reads an outer `a`.
- **Values with a type.** The old representer dropped the type from `var x T = v`, unless `v` was a literal and `T` wasn't `string`, `int`, `float64`, `complex128` or `bool`. Rosetta writes `T(v)`, unless `v` is already a literal of type `T` or a conversion to `T`, so `var a float64 = 1` is `a := float64(1)` and stays apart from `a := 1`. It keeps the `var` if `T` isn't a named type, as in `var m map[string]int = make(map[string]int)`.

## Spellings that share a representation

Go's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- Quote style: `` `a` `` → `"a"`, and `` `a\n` `` → `"a\\n"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\101"` → `"A"`, and `"\u00e9"` → `"é"`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `*(int)` → `*int`.
- A `;` between statements: `a := 1; g(a)` → the two statements on separate lines.
- A trailing comma after the last item: `[]int{1, 2,}` → `[]int{1, 2}`.
- A group of declarations: `var (` with `a = 1` and `b = 2` on their own lines → `var a = 1` and `var b = 2`, the same for `type`, and `import ("fmt")` → `import "fmt"`.

## Analysis

The analysis replaces the old Go analyzer (`exercism/go-analyzer`), for the three exercises it covered: two-fer, hamming and raindrops.
It gives the same comment keys and params, apart from the differences listed below.
The old analyzer gave its comments no type, and gave each one a severity.
This analysis gives each comment a type that fits its text.
A comment that asks for a specific change is actionable.
A comment that gives a tip the student can ignore is informative, such as a note that comparing bytes is safe for ASCII strands.
The informative comments are `custom_error_created`, `section_about_comments`, two-fer's `plus_used_for_concatenation`, hamming's `comparing_bytes`, `comparing_bytes_disguised_as_runes`, `mixture_of_runes_and_bytes`, `rune_index_used_with_bytes`, `lossy_rune_to_byte_conversion` and `hamming_is_case_sensitive`, and raindrops' `plus_equal_comment`.

### Ported as they were

- General: `omitted_error_message`, `fmt_errorf_without_parameter`, `custom_error_created`, `strings_compare_used` and `strings_trim_space_used` (two-fer and hamming).
- Two-fer: `strings_join_used_for_concatenation`, `plus_used_for_concatenation`, `find_minimal_conditional`, `use_fmt_placeholder_for_string`, `extra_name_variable_created`, `missing_package_comment`, `missing_function_comment`, `wrong_package_comment`, `wrong_function_comment`, and `section_about_comments` alongside any of those four.
- Hamming: `comparing_bytes_disguised_as_runes`, `use_of_naked_returns`, `use_zero_values_on_error_return`, `strings_split_used`, `defining_empty_error`, `hamming_is_case_sensitive`, `minimize_slice_of_rune_conversions` and `return_on_error_case`.
- Raindrops: `all_combinations_implemented`, `concatenation_via_fmt` and `multiple_loops`.

### Ported with a change

The analysis has no type information, so a check that needs a value's type looks at how the value was made.

- `go.general.taking_length_of_string_to_check_empty` holds for a parameter declared as `string`. The old analyzer knew the type of every variable.
- `go.general.length_smaller_zero_impossible` holds for `len(x) <= 0` and `len(x) < 1`, either way round. The old analyzer also gave it for `1 < len(x)`, which is a real check.
- `go.general.use_variable_assignment` holds for a `var` declaration followed straight away by an assignment to the variable. The old analyzer also found an assignment later in the same block. Its `line` param held the declaration's source, which the analysis can't give, and the comment's text doesn't use it.
- `go.general.remove_extra_variable` holds for a variable that is returned in the statement after its declaration. The old analyzer gave it for any variable used once in the same block.
- Two-fer's `strings_builder_used_for_concatenation` holds for a `strings.Builder`, and `strings_join_used_for_concatenation` for a call to `strings.Join`. The old analyzer gave them for any name `Builder` or `Join`.
- Two-fer's `replace_stub_comments` holds for a comment with the stub's text. The old analyzer gave it whenever the word "stub" appeared anywhere.
- Two-fer's `work_with_any_provided_name` holds for "Alice" or "Bob" in a string in `ShareWith`. The old analyzer also looked in comments.
- Hamming's `mixture_of_runes_and_bytes` holds for a comparison of a rune from ranging over a strand with `rune(b[i])`, and `rune_index_used_with_bytes` for indexing a strand by the index from ranging over a strand. `comparing_bytes` holds for a comparison of `a[i]` with `b[i]` on the two strands. `lossy_rune_to_byte_conversion` holds for `byte(r)` on a rune from ranging over a strand. The old analyzer used each value's type.
- Hamming's `rune_or_byte_to_string_conversion` holds for two `string(...)` conversions in any `range` loop. The old analyzer looked only at the first loop.
- Hamming's `error_msg_not_capitalized_nor_punctuated` holds for a message that ends with `.`, or starts with a capital followed by a lower-case letter. The old analyzer compared the end of the literal with its closing quote, so it never found the `.`.
- Hamming's `use_increase_operator` holds for `x += 1`, `x = x + 1` and `x = 1 + x`. The old analyzer gave it for any `+` in the first loop, such as `a[i+1]`.
- Hamming's `invert_if_for_happy_path_on_left` holds for an `if` with an `==` condition and a loop in its first branch. The old analyzer also looked in the `else` branch.
- Hamming's `extra_if_strings_empty` holds for an `if` in `Distance` that checks for an empty string (with `== ""` or `len(x) == 0`) and returns `0, nil`. The old analyzer gave it for any `return 0, nil` in a solution with three or more `if`s.
- Raindrops' `string_builder_used` holds for a `strings.Builder` or a `bytes.Buffer`, with the type as `function`. The old analyzer gave it for any name `Builder` or `Buffer`.
- Raindrops' `remove_extra_bool` holds for a variable set to `true` or `false` in `Convert` and then tested on its own, or with `!`, by an `if` in the function's body. The old analyzer looked for any boolean, such as `isPling := n%3 == 0`, which the comment's text doesn't describe.
- Raindrops' `extensive_for_loop` holds for a loop with a condition that uses `Convert`'s parameter. The old analyzer also gave it for any loop that didn't go from 3 to 7 in steps of 2.
- Raindrops' `loop_over_a_map` holds for a `range` over a map literal, or over a variable given a map literal. The old analyzer used the variable's type. As before, the analysis skips it when `multiple_loops` holds.
- Raindrops' `plus_equal_comment` holds for `s = s + x`. The old analyzer gave it for any assignment with a `+`, such as `s = a + b`.

### Left out

- Comments that only fire on code that fails its tests: `go.general.syntax_error`, `go.general.remove_main_function_and_correct_package_name`, `go.two-fer.missing_share_with_function`, `go.two-fer.sharewith_signature_changed`, `go.hamming.missing_distance_function`, `go.hamming.distance_signature_changed`, `go.raindrops.missing_entry_function` and `go.raindrops.entry_signature_changed`.
- Output from linters the student can run: `go.general.gofmt_not_used` and `go.general.golint_not_satisfied`.
- `go.raindrops.use_strconv_itoa` gave a comment to every solution that didn't call `strconv.Itoa`, including ones that used `fmt.Sprint`.
- `go.general.remove_extra_function` gave a comment to any solution with a helper function, and has no text.
- `go.hamming.declare_variable_when_needed_not_start_of_function` needs to know where each variable is declared and used, which is more than a short check.
- `go.general.avoid_init_function` and `go.general.avoid_printing_and_logging` have text, but the old analyzer never gave them.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments and `package` and `import` lines by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the package clause and imports at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
