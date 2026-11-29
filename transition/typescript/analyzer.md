# How Rosetta differs from the original TypeScript analyzer

Rosetta analyses two-fer, the only exercise covered by the original analyzer, and gives the original comment keys and params.
It asks the same questions as JavaScript's two-fer analysis, with TypeScript's keys and a check of the parameter's type, so [JavaScript's analyzer.md](../javascript/analyzer.md#two-fer) describes the same changes for JavaScript.
Each comment keeps the type given by the original analyzer.

## Two-fer

### Changes

Students no longer get these comments:

- `typescript.general.no_method`, `typescript.general.no_named_export`, `typescript.general.no_parameter`, `typescript.generic.parse_error` and `typescript.general.error_captured_no_source`, which only fired on a failing solution. For example, `export const twoFer = (): string => 'One for you, one for me.';` used to get `typescript.general.no_parameter`, and now gets no comment. Students only see the analysis once their tests pass, so these never reached anyone.
- `typescript.two-fer.redirect_incorrect_string_template`, which only explained a referral to a mentor. The website no longer reads the analysis's status, so there is no referral to explain.

`typescript.general.prefer_explicit_return_type` now fires on fewer solutions. It fires if `twoFer` has no return type, which is what its text asks for. The original analyzer also gave it for any return type other than `string`. For example, `type Greeting = string;` followed by ``export function twoFer(name = 'you'): Greeting { return `One for ${name}, one for me.`; }`` used to get this comment, and now gets none.

Its `signature` param now ends with the function's parameters, such as `const twoFer = (name = 'you')`, so its text shows `const twoFer = (name = 'you'): <return-type> {}`. The original analyzer added ` ...` for the body, such as `static twoFer(name?: string) ...`.

### Fixes

The following comments now fire on more solutions:

- `typescript.general.prefer_strict_equality` fires for `==` or `!=` anywhere in `twoFer`. The original analyzer only looked at an `if` on the parameter. For example, this function used to get only `typescript.two-fer.optimise_default_value`, and now also gets `typescript.general.prefer_strict_equality`:
  ```typescript
  export function twoFer(name?: string): string {
    const who = name == null ? 'you' : name;
    return `One for ${who}, one for me.`;
  }
  ```
- `typescript.general.prefer_templated_strings` fires for `+` with a string anywhere in `twoFer`. The original analyzer only gave it to a one-line solution with `'you'` as the default. For example, this function used to get no comment, and now gets `typescript.general.prefer_templated_strings`:
  ```typescript
  export function twoFer(name = 'you'): string {
    const greeting = 'One for ' + name;
    return greeting + ', one for me.';
  }
  ```
- `typescript.two-fer.optimise_default_value` fires if `twoFer` has one `if` or ternary and it tests the parameter. For a ternary, the original analyzer looked at its branches, and Rosetta looks at its test, as for an `if`. For example, `export const twoFer = (name?: string): string => name ? 'One for ' + name + ', one for me.' : 'One for you, one for me.';` used to get no comment, and now gets `typescript.two-fer.optimise_default_value` and `typescript.general.prefer_templated_strings`.
- `typescript.two-fer.optimise_explicitly_default_value` also fires for `name ?? 'you'`, which does the same as `name || 'you'`. For example, ``export const twoFer = (name?: string): string => `One for ${name ?? 'you'}, one for me.`;`` used to get no comment, and now gets this one.
- `typescript.two-fer.export_inline` fires for any `export { }` list. The original analyzer only gave it to a solution it approved. For example, this function used to get only `typescript.two-fer.optimise_default_value`, and now also gets `typescript.two-fer.export_inline`:
  ```typescript
  function twoFer(name?: string): string {
    if (!name) name = 'you';
    return `One for ${name}, one for me.`;
  }
  export { twoFer };
  ```

`typescript.general.unexpected_boxed_type` now fires on fewer solutions. It fires for `String`, `Number`, `Boolean` and `Object`, the boxed types named in its text. The original analyzer gave it for any named type. For example, `type Name = string;` followed by ``export function twoFer(name: Name = 'you'): string { return `One for ${name}, one for me.`; }`` used to get this comment, telling the student to use `name`, and now gets none.

`typescript.general.unexpected_splat_args` now gives the type of one item in its `parameter.type` param. The original analyzer gave the type of the whole rest parameter, so its text showed `string[][]`. For example, `export function twoFer(...names: string[]): string` used to get the comment with `parameter.type: string[]`, and now gets `parameter.type: string`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
