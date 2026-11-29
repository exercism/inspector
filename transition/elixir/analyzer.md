# How Rosetta differs from the original Elixir analyzer

Rosetta analyses the 41 exercises that the original analyzer had rules for, with the same comment keys, params and types.
Every other exercise gets the common checks, such as `elixir.solution.list_prepend_head`, as it did with the original analyzer.

## Every exercise

Students no longer get these comments:

- `elixir.general.feedback_request` asked for feedback on the other comments. The original analyzer added it to every analysis with an essential or actionable comment. For example, a lasagna solution with `def remaining_minutes_in_oven(m), do: 40 - m` used to get `elixir.lasagna.function_reuse` and `elixir.general.feedback_request`, and now gets only `elixir.lasagna.function_reuse`. We'll use consistent rules in the website for nudges like this.
- `elixir.solution.compiler_warnings` passed on the compiler's warnings. Rosetta doesn't run the Elixir compiler. For example, a lasagna `alarm` that sets `x = 1` and never reads it used to get this comment, and now gets none. We'll take these from the test-runner instead.
- `elixir.solution.private_helper_functions` compared the solution's public functions with the exemplar's. For example, a lasagna solution with an extra `def helper, do: 1` used to get this comment, and now gets none. It flagged correct solutions that were written differently from the exemplar.

The following comments now fire on fewer solutions:

- `elixir.solution.use_function_capture` no longer fires on a function with no arguments, because its body can be a variable. For example, `fn -> 2 end` used to get the comment, and now doesn't. `fn x -> to_string(x) end` still gets it, with `expected: "&to_string/1"`.
- `elixir.solution.indentation` fires on a tab at the start of a line. The original analyzer counted every tab outside a string. For example, `def alarm, do:` followed by a tab and `"Ding!"` used to get the comment, and now doesn't. A tab later in a line isn't indentation.

The following comments now fire on more solutions, or on different ones:

- `elixir.solution.raise_fn_clause_error` also fires on `raise FunctionClauseError, message`. For example, `raise FunctionClauseError, "no"` used to get no comment, and now gets this one.
- `elixir.solution.todo_comment` fires on `# TODO` or `# FIXME` as a whole word, at the start of a line or after a space. The original analyzer left out the text inside strings, and accepted any word that starts with `TODO`. For example, `"Ding! # TODO"` used to get no comment, and now gets this one. `# Todos: none` used to get it, and now doesn't. Rosetta drops comments before it reads the code, so this check searches the text of the file, and can't tell a string from a comment.

## Basketball-website

`elixir.basketball-website.get_in` also counts `Kernel.get_in`. For example, `def get_in_path(data, path), do: Kernel.get_in(data, String.split(path, "."))` used to get the comment, and now doesn't.

## Boutique-inventory

An essential comment now ends the analysis, so a solution gets at most one essential comment. The original analyzer gave every comment, with the essential ones first. For example, a solution that uses `Enum.sort` in `sort_by_price` and `Enum.sum` in `total_quantity` used to get `elixir.boutique-inventory.use_enum_sort_by` and `elixir.boutique-inventory.use_enum_reduce`, and now gets only `elixir.boutique-inventory.use_enum_sort_by`. Some analyzers already worked this way, and it's how essential comments were meant to work.

## Dancing-dots

`elixir.dancing-dots.annotate_impl_animation` accepts `@impl DancingDots.Animation` or `@impl Animation` on any clause of a callback. The original analyzer needed it on the first clause, and accepted `@impl Animation` only after `alias DancingDots.Animation, as: Animation`. For example, a `handle_frame` with `@impl DancingDots.Animation` above its second clause used to get the comment, and now doesn't.

## German-sysadmin

`elixir.solution.no_integer_literal` fires on a code point such as `97` written as a number on its own. The original analyzer searched the source for the digits anywhere, and gave the comment to any solution with no `?a`-style code point at all. For example, a solution that has no `?_` and sets `@max 1950` used to get the comment, because `1950` holds `95`, and now doesn't.

## Guessing-game

`elixir.guessing-game.use_default_argument` accepts a default on any argument of `compare`. The original analyzer needed it on the second. For example, `def compare(secret_number \\ 0, guess)` used to get the comment, and now doesn't.

## Need-for-speed

Students no longer get `elixir.need-for-speed.do_not_modify_code`, which asked for one exact shape of code, so it flagged correct solutions written another way.

## New-passport

Students no longer get `elixir.new-passport.do_not_modify_code`, which asked for one exact shape of code, so it flagged correct solutions written another way.

## Newsletter

`elixir.newsletter.open_log_uses_option_write` accepts other options next to `:write`, because the comment only asks for `:write`. The original analyzer needed the list `[:write]`. For example, `File.open!(path, [:write, :utf8])` used to get the comment, and now doesn't.

## Rpg-character-sheet

Students no longer get `elixir.rpg-character-sheet.ends_with_IO_inspect`, which asked for one exact shape of code, so it flagged correct solutions written another way.

`elixir.rpg-character-sheet.IO_inspect_uses_label` accepts `IO.inspect(label: ...)` after a pipe, and other options next to `label:`. For example, `|> IO.inspect(label: "Your character")` at the end of `run` used to get the comment, and now doesn't.

## Rpn-calculator-output

Students no longer get `open_before_try`, `write_in_try`, `output_in_else` or `close_in_after`, which asked for one exact shape of code, so they flagged correct solutions written another way.

## Take-a-number

`elixir.take-a-number.do_not_use_abstractions` also fires on `use Agent` or `use GenServer` with options. For example, `use Agent, restart: :temporary` used to get no comment, and now gets this one.

## Take-a-number-deluxe

`elixir.take-a-number-deluxe.use_genserver` accepts `use GenServer` with options. For example, `use GenServer, restart: :temporary` used to get the comment, and now doesn't.

## Two-fer

Students no longer get `elixir.two-fer.wrong_specification` or `elixir.two-fer.use_function_level_guard`, which asked for one exact shape of code. For example, a solution with `@spec two_fer(binary) :: binary` used to get `elixir.two-fer.wrong_specification`, and now gets no comment. These comments flagged correct solutions written another way.

`elixir.two-fer.use_of_function_header` fires only if `two_fer` has a header and one clause with a body, because a header is only needed for several clauses. The original analyzer gave it for any header with the default `"you"`. For example, `def two_fer(name \\ "you")` followed by two clauses, `two_fer("you")` and `two_fer(name) when is_binary(name)`, used to get the comment, and now doesn't.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
