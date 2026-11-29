# How Rosetta differs from the original R representer

R had no representer of its own, so it used Basic, the token-based representation.
These are the R-specific changes from Basic:

- **The names defined by the solution no longer matter.** These are the functions and variables assigned with `<-`, `<<-`, `=` or `->`, parameters, loop variables, and the fields assigned with `$`. For example, `leap <- function(year) year %% 4 == 0` and `is_leap <- function(y) y %% 4 == 0` used to get different representations, and now generate the same representation. So do `robot <- list()` with `robot$direction <- "north"`, and `r <- list()` with `r$facing <- "north"`.
- **Line breaks and `;` no longer matter.** For example, `x <- 1; y <- 2` on one line and the same two statements on two lines now generate the same representation.
- **`library` and `require` calls count as imports, and so does the line that installs a missing package.** For example, `library(stringr)` followed by `x <- str_length(s)` used to get a different representation from `x <- str_length(s)` on its own, and now generates the same representation. So does `if (!require(stringr)) install.packages("stringr")` followed by the same line.
- **A number is written as its value, and `1L` stays apart from `1`.** R stores `1e9`, `1000000000` and `1000000000.0` as the same double, so they now generate the same representation. `1L` is an integer, so `x <- 1L` and `x <- 1` still get different representations.
- **The other ways to write an assignment, a power, a lambda or a call no longer matter.** For example, `1 -> x` and `x <- 1` used to get different representations, and now generate the same representation. So do `a ** 2` and `a ^ 2`, `\(x) x` and `function(x) x`, `x |> f(y)` and `f(x, y)`, `` `f`(x) `` and `f(x)`, and `list("a" = 1)` and `list(a = 1)`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

R's parser reads each of these pairs as the same program, so Rosetta gives them one representation.
Basic kept each of them as written.

- Quote style: `'you'` → `"you"`.
- A raw string and the same string with escapes: `r"(a\n)"` → `"a\\n"`.
- An escape and the character it stands for: `'a\'b'` → `"a'b"`.
- Number syntax: `1.50` → `1.5`, `1.0` → `1`, `0x1F` → `31`, `1e3` → `1000` and `0x1FL` → `31L`.
- Brackets that only group: `(a * b) + c` → `a * b + c`. R's parser keeps them, but they only change whether a value is printed at the top level, which a passing solution never relies on.
- A right assignment: `1 -> x` → `x <- 1`, and `1 ->> x` → `x <<- 1`.
- The power operator: `a ** 2` → `a ^ 2`.
- The short lambda: `\(x) x` → `function(x) x`.
- A pipe and the call it makes: `x |> f(z)` → `f(x, z)`, and `x |> f(z, w = _)` → `f(z, w = x)`.
- A name in backticks: `` `f`(x) `` → `f(x)`.
- An argument name in quotes: `list("a" = 1)` → `list(a = 1)`.
- A `;` at the end of a statement: `x <- 1;` → `x <- 1`.
