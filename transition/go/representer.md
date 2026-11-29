# How Rosetta differs from the original Go representer

[suggestions.md](./suggestions.md) lists further changes for the maintainers to discuss.

These are the Go-specific changes:

- **A type defined by the solution gets the same placeholder everywhere.** The original representer renamed the type where it was defined, but kept its name where it was the type of a parameter or field. For example, `type sound string` with `func F(s sound) sound`, and `type noise string` with `func F(s noise) noise`, used to get different representations, and now generate the same representation.
- **Formatting no longer changes the order of the declarations.** We sort the declarations at the top of the file by their code. The original representer sorted them by their length in the source, so a function spread over more lines could move. For example, `func A() int { return 1 }` followed by a three-line `func B`, and the same file with `func A` spread over several lines, used to get different representations, and now generate the same representation.
- **A group of types or variables is the same as the declarations written one by one.** A group of constants stays whole, because `iota` depends on it. For example, `type (` with `A int` and `B string` inside, and `type A int` followed by `type B string`, now generate the same representation.
- **A `var` without a value is written with the zero value of its type:** `false`, `0.0` and `0i` for `bool`, `float64` and `complex128`, and `T{}` for a struct or array type defined in the file or a standard library type such as `strings.Builder`. The original representer wrote `T(0)` for every type other than `int` and `string`. For example, `var a bool` used to become `a := bool(0)`, and now generates the same representation as `a := false`.
- **Other `var`s without a value stay apart.** The original representer wrote the same text for every slice, map, pointer and package type, so `var xs []int` and `var xs map[string]bool`, each followed by `return len(xs)`, used to generate the same representation. Now they're different, because a slice and a map are different values and a mentor may comment differently on them.
- **A `var` with a type and a value keeps its type.** We write it as `T(v)`, unless `v` is already a literal of type `T` or a conversion to `T`, and keep the `var` if `T` isn't a named type. The original representer usually dropped the type. For example, `var a float64 = 1` used to generate the same representation as `a := 1`, and `var m map[string]int = make(map[string]int)` with `m := make(map[string]int)`. Now each pair is different. Rosetta can't see the type of each value, so it keeps the type the student wrote, and in the first pair `a` is a `float64` in one solution and an `int` in the other.
- **An import of `_` stays**, such as `import _ "embed"`, because it runs the package's code. We strip every other import.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Go's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
The original representer printed strings, numbers and brackets as they were written.

- Quote style: `` `a` `` → `"a"`, and `` `a\n` `` → `"a\\n"`.
- An escape and the character it stands for: `"\x41"` → `"A"`, `"\101"` → `"A"`, and `"é"` → `"é"`.
- Number syntax: `1_000` → `1000`, `0x1F` → `31`, `017` → `15`, `0o17` → `15`, `0b11` → `3`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `(a * b) + c` → `a * b + c`, and `*(int)` → `*int`.
- A `;` between statements: `a := 1; g(a)` → the two statements on separate lines.
- A trailing comma after the last item: `[]int{1, 2,}` → `[]int{1, 2}`.
- A group of declarations: `var (` with `a = 1` and `b = 2` on their own lines → `var a = 1` and `var b = 2`, the same for `type`, and `import ("fmt")` → `import "fmt"`.
