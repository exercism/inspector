# How Rosetta differs from the original Perl analyzer

The original analyzer had no rules for any exercise. It ran Perl::Critic with 14 policies on every `.pm` file in `lib/`, and passed on each warning as `perl5.general.perlcritic`.
Rosetta has no analysis for Perl yet, so students no longer get these comments, and the analysis gives the error `not_supported`.

For example, `sub hello () { 'Goodbye, Mars!'; }` used to get `perl5.general.perlcritic` with the description `Subroutine "hello" does not end with "return"`, and now gets no comment.
Students can still run Perl::Critic themselves.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed.
- Comments that pass on a general linter's output are removed.
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
