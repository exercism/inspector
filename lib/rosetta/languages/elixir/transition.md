# Elixir's transition

This file says how the Elixir outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old Elixir representer (`exercism/elixir-representer`).
It matches what the old representer did, apart from the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and these differences:

- The name given with `as:` in `alias Foo.Bar, as: B` keeps its name. The engine drops every `alias`, so `B` is never defined. The old representer renamed it.
- `@type t(a) :: ...` and `@callback f(x) :: y` don't rename `t` and `f`, because only a type without parameters counts as a definition. The old representer renamed both.
- An attribute counts as defined only if the solution reads it, so that Elixir's own attributes (`@impl`, `@behaviour`, `@enforce_keys`) keep their names. The old representer kept a list of Elixir's attributes, and renamed every other one.

## Spellings that share a representation

Elixir's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- Quote style: a heredoc holding `a` and `b` on two lines → `"a\nb\n"`, and `:"abc"` → `:abc`.
- An escape and the character it stands for: `"a\sb"` → `"a b"`.
- A character and its code: `?a` → `97`.
- An empty charlist and an empty list: `''` → `[]`.
- Number spelling: `1_000` → `1000`, `0x1F` → `31`, `0b11` → `3`, `0o17` → `15`, `1.50` → `1.5` and `1.0e3` → `1000.0`.
- Brackets that only group: `(x * y) + 1` → `x * y + 1`.
- Brackets around a call's arguments: `String.upcase(x)` → `String.upcase x`, and `Mod.g()` → `Mod.g`.
- Empty brackets after a pipe: `x |> g` → `x |> g()`.
- Empty brackets after a type in `@spec` and `@type`: `integer()` → `integer`.
- A trailing comma after the last item: `[1, 2,]` → `[1, 2]`.
- A `;` between statements: `a = 1; a + x` → `a = 1` and `a + x` on two lines.
- The `do:` keyword and a `do` block: `def f(x), do: x + 1` → `def f(x) do x + 1 end`, and `if x, do: 1, else: 2` → `if x do 1 else 2 end`.
- Keyword lists and map keys: `[a: 1]` → `[{:a, 1}]`, `%{a: 1}` → `%{:a => 1}`, and `g(x, a: 1)` → `g(x, [a: 1])`.

## Analysis

The analysis replaces the old Elixir analyzer (`exercism/elixir-analyzer`), for the 41 exercises it had rules for.
It gives the same comment keys, params and types.
Each exercise turns on the old analyzer's common checks, apart from the ones the old analyzer left out for it: rpn-calculator and rpn-calculator-output leave out `no_rescue`, and rpg-character-sheet leaves out `debug_functions`.

These differences apply to every exercise:

- An essential comment ends the analysis. The old analyzer gave every comment, with the essential ones first.
- The old analyzer ran its common checks on every Elixir exercise. This analysis runs them only on the 41 exercises.
- A rule about a function also looks in the helpers it calls, as the old analyzer did. It finds the function by name in any module.

### Rules ported as they were

- The common checks `list_prepend_head`, `unless_with_else`, `deprecated_random_module`, `debug_functions`, `last_line_assignment`, `function_name_snake_case`, `module_attribute_name_snake_case`, `module_pascal_case`, `def_with_is`, `defguard_with_question_mark`, `defmacro_with_is_and_question_mark`, `function_annotation_order`, `boilerplate_comment` and `no_rescue`.
- Basketball-website, bird-count, boutique-inventory, boutique-suggestions, chessboard, community-garden, file-sniffer, freelancer-rates, german-sysadmin's `no_string` and `use_case`, gotta-snatch-em-all, high-score, high-school-sweetheart, language-list, lasagna, leap, library-fees, log-level, name-badge, need-for-speed's two import rules, new-passport's `use_with` and `use_with_else`, pacman-rules, remote-control-car, rpg-character-sheet's `welcome_ends_with_IO_puts` and `run_uses_other_functions`, rpn-calculator-inspection, rpn-calculator-output's `try_rescue_else_after`, take-a-number-deluxe, top-secret, wine-cellar, accumulate, list-ops, sieve, strain and square-root.
- Dna-encoding's `use_recursion` and `use_tail_call_recursion`, with the same params.
- Two-fer's `use_specification`, `use_default_param`, `use_guards`, `use_string_interpolation`, `use_of_aux_functions` and `use_module_doc`.

### Rules ported with a change

- `use_function_capture` looks for `fn` with one to three arguments and for `&f(&1)`. The old analyzer also gave it for `fn -> x end`, where `x` can be a variable, so this analysis leaves that case out.
- `raise_fn_clause_error` also holds for `raise FunctionClauseError, message`.
- `variable_name_snake_case` reads the names bound by patterns. Every variable is bound somewhere, so it finds the same names.
- `indentation` holds for a tab at the start of a line. The old analyzer counted the tabs outside strings.
- `todo_comment` holds for `# TODO` or `# FIXME` after a space or at the start of a line, so a `#` inside a string rarely counts.
- `no_integer_literal` (german-sysadmin) holds for a code point such as `97` written as a number. The old analyzer searched the source for the digits anywhere, so `95` in any number counted, and it also gave the comment to a solution with no `?a` at all.
- Basketball-website's `get_in` also counts `Kernel.get_in`.
- Captains-log's `use_rand_uniform` holds unless `random_stardate` calls `:rand.uniform` or `:random`. The old analyzer hid it with the comments on `Enum.random`, `:rand.uniform_real` and `:random`. The first two are essential, so they end the analysis first.
- Dancing-dots' `annotate_impl_animation` accepts `@impl DancingDots.Animation` or `@impl Animation` on any clause of a callback. The old analyzer needed it on the first clause, and followed `alias ..., as:`.
- Dancing-dots' `do_not_reimplement_init` holds for any `init/1` in DancingDots.Flicker with one expression in its body, as the old analyzer's pattern did.
- Guessing-game's `use_default_argument` holds for a default on any argument of `compare`. The old analyzer needed it on the second.
- Newsletter's `open_log_uses_option_write` accepts other options with `:write`, such as `[:write, :utf8]`, because the comment only asks for `:write`. The old analyzer needed the list `[:write]`.
- Newsletter's `log_sent_email_returns_implicitly` no longer waits for `log_sent_email_prefer_io_puts`. A function that ends with `IO.write` can't end with `:ok`, so the two never held together.
- Rpg-character-sheet's `IO_inspect_uses_label` also holds for `IO.inspect(label: ...)` after a pipe, and with other options.
- Take-a-number's `do_not_use_abstractions` also holds for `use Agent` or `use GenServer` with options.
- Take-a-number-deluxe's `use_genserver` also holds for `use GenServer` with options.
- Two-fer's `use_of_function_header` holds for a header when `two_fer` has one clause with a body, because the comment says a header is only needed for several clauses. The old analyzer gave it for any header with the default `"you"`.

### Rules left out

- `elixir.general.file_not_found` and `elixir.general.parsing_error` only hold for a solution that can't pass its tests.
- `elixir.general.feedback_request` is a request for feedback on the other comments.
- `elixir.solution.same_as_exemplar` celebrates the exemplar, which the website does.
- `elixir.solution.compiler_warnings` needs the Elixir compiler.
- `elixir.solution.private_helper_functions` compares the public functions with the exemplar's.
- `elixir.need-for-speed.do_not_modify_code` and `elixir.new-passport.do_not_modify_code` compare the stub's code with one exact shape.
- `elixir.two-fer.wrong_specification` and `elixir.two-fer.use_function_level_guard` ask for the exemplar's spec and guard.
- `elixir.rpg-character-sheet.ends_with_IO_inspect` asks for `run` to end with `IO.inspect`, although other endings pass the tests.
- `elixir.rpn-calculator-output.open_before_try`, `write_in_try`, `output_in_else` and `close_in_after` ask for the exemplar's code in each block of the `try`.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found `@moduledoc`, `@doc` and `@typedoc` by their text, with one rule for each way of quoting the docstring.
This service matches them as code in the solution's syntax tree, so it removes them however they are written, including `@doc false`.
It removes every comment wherever it is, and keeps the first 15 lines of the main file, where snippet-extractor kept 10.
