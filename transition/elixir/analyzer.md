Rosetta replaces `exercism/elixir-analyzer` for Elixir.
[The README](../README.md#analyzer) lists the differences that apply to every language.
Rosetta analyses the 41 exercises that the old analyzer had rules for, with the same comment keys, params and types.

- The common checks, such as `elixir.solution.list_prepend_head`, run only on those 41 exercises. The old analyzer ran them on every exercise.
- An essential comment ends the analysis. The old analyzer gave every comment.
- Students no longer get `elixir.general.feedback_request`, `elixir.solution.compiler_warnings`, `elixir.solution.private_helper_functions`, or the comments that ask for one exact shape of code.
- Some rules accept more ways of writing the same thing, such as `@impl` on any clause and other options next to `:write`.

## Comments students no longer get

- The common checks no longer run on the exercises without rules of their own.
  In hamming, `def pad(x, xs), do: [x] ++ xs` got `elixir.solution.list_prepend_head`. Now it gets no comment.
- No comment asks for feedback on the other comments. The old analyzer added `elixir.general.feedback_request` to every analysis with an essential or actionable comment.
  A lasagna solution with `def remaining_minutes_in_oven(m), do: 40 - m` got `elixir.lasagna.function_reuse` and `elixir.general.feedback_request`. Now it gets only `elixir.lasagna.function_reuse`.
- No comment passes on the compiler's warnings, because Rosetta doesn't run the Elixir compiler.
  A lasagna `alarm` that sets `x = 1` and never reads it got `elixir.solution.compiler_warnings`. Now it gets no comment.
- No comment compares the solution's public functions with the exemplar's.
  A lasagna solution with an extra `def helper, do: 1` got `elixir.solution.private_helper_functions`. Now it gets no comment.
- No comment asks for one exact shape of code: `elixir.need-for-speed.do_not_modify_code`, `elixir.new-passport.do_not_modify_code`, `elixir.two-fer.wrong_specification`, `elixir.two-fer.use_function_level_guard`, `elixir.rpg-character-sheet.ends_with_IO_inspect`, and rpn-calculator-output's `open_before_try`, `write_in_try`, `output_in_else` and `close_in_after`.
  A two-fer solution with `@spec two_fer(binary) :: binary` got `elixir.two-fer.wrong_specification`. Now it gets no comment.
- `elixir.solution.use_function_capture` no longer fires on a function with no arguments, because its body can be a variable.
  `fn -> 2 end` got `elixir.solution.use_function_capture`. Now it gets no comment. `fn x -> to_string(x) end` still gets it, with `expected: "&to_string/1"`.

## Comments that fire differently

- An essential comment ends the analysis, so a solution gets at most one essential comment. The old analyzer gave every comment, with the essential ones first.
  A boutique-inventory solution that uses `Enum.sort` in `sort_by_price` and `Enum.sum` in `total_quantity` got `elixir.boutique-inventory.use_enum_sort_by` and `elixir.boutique-inventory.use_enum_reduce`. Now it gets only `elixir.boutique-inventory.use_enum_sort_by`.
- `elixir.solution.raise_fn_clause_error` also fires on `raise FunctionClauseError, message`.
  `raise FunctionClauseError, "no"` got no comment. Now it gets `elixir.solution.raise_fn_clause_error`.
- `elixir.solution.indentation` fires on a tab at the start of a line. The old analyzer counted every tab outside a string.
  `def alarm, do:` followed by a tab and `"Ding!"` got `elixir.solution.indentation`. Now it gets no comment.
- `elixir.solution.todo_comment` fires on `# TODO` or `# FIXME` at the start of a line or after a space, as a whole word. The old analyzer left out the text inside strings, and accepted any word that starts with `TODO`.
  `"Ding! # TODO"` got no comment. Now it gets `elixir.solution.todo_comment`. `# Todos: none` got `elixir.solution.todo_comment`. Now it gets no comment.
- German-sysadmin's `elixir.solution.no_integer_literal` fires on a code point such as `97` written as a number on its own. The old analyzer searched the source for the digits anywhere, and gave the comment to any solution with no `?a`-style code point at all.
  A solution that has no `?_` and sets `@max 1950` got `elixir.solution.no_integer_literal`, because `1950` holds `95`. Now it gets no comment.
- Basketball-website's `elixir.basketball-website.get_in` also counts `Kernel.get_in`.
  `def get_in_path(data, path), do: Kernel.get_in(data, String.split(path, "."))` got `elixir.basketball-website.get_in`. Now it gets no comment.
- Dancing-dots' `elixir.dancing-dots.annotate_impl_animation` accepts `@impl DancingDots.Animation` or `@impl Animation` on any clause of a callback. The old analyzer needed it on the first clause, and accepted `@impl Animation` only after `alias DancingDots.Animation, as: Animation`.
  A `handle_frame` with `@impl DancingDots.Animation` above its second clause got `elixir.dancing-dots.annotate_impl_animation`. Now it gets no comment.
- Guessing-game's `elixir.guessing-game.use_default_argument` accepts a default on any argument of `compare`. The old analyzer needed it on the second.
  `def compare(secret_number \\ 0, guess)` got `elixir.guessing-game.use_default_argument`. Now it gets no comment.
- Newsletter's `elixir.newsletter.open_log_uses_option_write` accepts other options next to `:write`, because the comment only asks for `:write`. The old analyzer needed the list `[:write]`.
  `File.open!(path, [:write, :utf8])` got `elixir.newsletter.open_log_uses_option_write`. Now it gets no comment.
- Rpg-character-sheet's `elixir.rpg-character-sheet.IO_inspect_uses_label` accepts `IO.inspect(label: ...)` after a pipe, and other options next to `label:`.
  `|> IO.inspect(label: "Your character")` at the end of `run` got `elixir.rpg-character-sheet.IO_inspect_uses_label`. Now it gets no comment.
- Take-a-number's `elixir.take-a-number.do_not_use_abstractions` also fires on `use Agent` or `use GenServer` with options.
  `use Agent, restart: :temporary` got no comment. Now it gets `elixir.take-a-number.do_not_use_abstractions`.
- Take-a-number-deluxe's `elixir.take-a-number-deluxe.use_genserver` accepts `use GenServer` with options.
  `use GenServer, restart: :temporary` got `elixir.take-a-number-deluxe.use_genserver`. Now it gets no comment.
- Two-fer's `elixir.two-fer.use_of_function_header` fires only if `two_fer` has a header and one clause with a body, because a header is only needed for several clauses. The old analyzer gave it for any header with the default `"you"`.
  `def two_fer(name \\ "you")` followed by two clauses, `two_fer("you")` and `two_fer(name) when is_binary(name)`, got `elixir.two-fer.use_of_function_header`. Now it gets no comment.
