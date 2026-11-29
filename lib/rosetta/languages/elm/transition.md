# Elm's transition

This file says how the Elm outputs of this service differ from the tools they replace, and why.

## Representation

The representation replaces the old Elm representer (`exercism/elm-representer`), which parsed the solution with elm-syntax, renamed every name that wasn't in its list of Elm's standard names or in the module's exposing list or imports, and printed the result as Elm code.
It matches what the old representer did, apart from the decisions that apply to every language, which [docs/how-it-works.md](../../../../docs/how-it-works.md) describes, and these differences:

- The list of what the module exposes is dropped, because every solution exposes what the tests use. The old representer printed it.
- Brackets that only group are dropped, so `f (g x)` and `f (g (x))` are the same. Brackets around an operator expression inside another one stay, as in `(a + b) * c`, because the grammar writes `a + b * c` as one flat list. The old representer printed every pair of brackets.
- A number is written as its value, so `0x1F` and `31` are the same, and so are `1.50` and `1.5`. The old representer kept a hexadecimal number as it was written. `1` and `1.0` stay apart, because Elm reads `1.0` as a Float.
- A constrained type variable keeps its name if it starts with `number`, `comparable`, `appendable` or `compappend`, as `comparable2` does, because Elm reads every such name as a constraint. The old representer kept only those four names exactly, and renamed `comparable2` like any other type variable.

## Spellings that share a representation

Elm's parser reads each of these pairs as the same program, so Rosetta gives them the same representation:

- Quote style: `"""a"""` → `"a"`.
- An escape in a string and the character it stands for: `"a\u{41}"` → `"aA"`, and `"\'"` → `"'"`.
- Number spelling: `0x1F` → `31`, `1.50` → `1.5` and `1e3` → `1000.0`.
- Brackets that only group: `g (h (x))` → `g (h x)`, and `(g x)` → `g x`. Brackets around an operator expression inside another one stay, as in `(a * b) + c`.

## Analysis

The analysis replaces the old Elm analyzer (`exercism/elm-analyzer`), for the 24 exercises it covered with rules that a passing solution can trigger.
It gives the same comment keys and types.

### Rules ported as they were

Each of these rules looks in the named function and in the functions of the module that it calls, as the old analyzer did.

- annalyns-infiltration: `use_bool_operators`, from all four of the old rules (`not` in `canFastAttack`, `||` in `canSpy`, and `||` or `&&` in `canSignalPrisoner` and `canFreePrisoner`).
- bandwagoner: `use_record_update_syntax` and `use_extensible_record_signature`.
- bettys-bike-shop: `use_signature` and `import_string`. Elm imports `String` by default, and the comment asks for the import as practice.
- bird-count: `do_not_use_list`.
- blorkemon-cards: `use_max`, `use_sort_by`, `use_shiny_power` and `use_case`.
- custom-set: `do_not_use_set`.
- githup-api: `decode_user_uses_id_and_name_helpers`, `decode_comment_uses_helper_functions` and `decode_comments_uses_decode_comment`.
- gotta-snatch-em-all: `use_singleton`, `use_set`, `use_diff`, `use_intersect`, `boringCards_use_fold`, `use_union`, `totalCards_use_fold` and `use_partition`.
- kurokos-clock: `use_showLocalDate_and_showLocalTime`.
- list-ops: `do_not_use_list`.
- lucians-luscious-lasagna: `reuse_functions`.
- marios-marvellous-lasagna: `use_let`.
- maze-maker: `room_use_treasure`, `maze_use_deadend_room_branch`, `use_maze_recursively`, `mazeOfDepth_use_deadend_room_branch` and `use_mazeOfDepth_recursively`.
- role-playing-game: `use_withDefault`.
- secrets: `use_all_helper_functions`.
- sieve: `do_not_use_division_or_modulo`.
- split-second-stopwatch: `no_stopwatch_type_alias` and `no_stopwatch_export_all`.
- strain: `do_not_use_filter`.
- ticket-please: `destructure_emptyComment_argument`, `destructure_numberOfCreatorComments_argument`, `destructure_numberOfCreatorComments_expressions`, `destructure_assignedToDevTeam_argument`, `destructure_assignedToDevTeam_expressions`, `destructure_assignTicketTo_argument`, `assignTicketTo_ignore_cases` and `assignTicketTo_use_record_update`.
- tisbury-treasure-hunt: `use_tuple_in_case`, `use_placeLocationToTreasureLocation` and `use_tuple_second`.
- top-scorers: `use_filter`, `use_insert`, `dont_use_sort`, `use_merge`, `use_foldl_and_updateGoalCountForPlayer` (from both of its old rules) and `use_withDefault`.
- tracks-on-tracks-on-tracks: `use_cons`, `use_length`, `use_reverse` and `use_case`.
- valentines-day: `use_case_statement`.
- zebra-puzzle: `do_not_hardcode_solution`.

### Changes that apply to every ported rule

- An essential comment ends the analysis, so a solution gets at most one essential comment. The old analyzer gave all of them.
- A rule that asks for a function, such as `Set.diff`, finds it when the module is imported under another name or the import exposes the function by name. If the module is imported with `exposing (..)`, the rule finds the function only when the code writes the module's name, such as `Set.diff`. The old analyzer looked up every name in the imported modules, so it found the function in all three cases.
- A rule that asks for an unqualified function, such as blorkemon-cards' `max`, also counts a record field with that name, such as `.max`.
- A rule about a function gives no comment if the solution doesn't define that function. The old analyzer gave the comment, but such a solution fails its tests.

### Rules left out

- The elm-review packages that the old analyzer ran on every exercise (`elm.common.no_unused.variables`, `elm.common.no_unused.parameters`, `elm.common.no_unused.patterns`, `elm.common.no_unused.custom_type_constructors`, `elm.common.no_unused.custom_type_constructor_args`, `elm.common.simplify`, `elm.common.no_debug` and `elm.common.camelCase`) are a general linter. This analysis doesn't run a linter.
- `elm.feedback_request` asked for feedback on the other comments. It isn't about the solution.
- treasure-factory's `do_not_change_given_signatures`, `incorrect_secureChest_signature` and `incorrect_uniqueTreasures_signature` compare each signature with one exact expected signature.
- The old analyzer had rules for two-fer, but never ran them, and their keys have no comment text.

## Snippet

The snippet replaces snippet-extractor (`exercism/snippet-extractor`).
Snippet-extractor found comments, `module` lines and `import` lines by the text at the start of each line.
This service reads the solution's syntax tree instead, so it removes every comment wherever it is, and skips the `module` declaration and the `import` statements at the top of the file, up to the first other statement.
It keeps the first 15 lines of the main file, where snippet-extractor kept 10.
