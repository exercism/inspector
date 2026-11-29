Rosetta replaces `exercism/perl5-analyzer` for Perl.
[The README](../README.md#analyzer) lists the differences that apply to every language.

- Students no longer get Perl::Critic's warnings as comments. Rosetta has no analysis for Perl yet, so the analysis gives the error `not_supported`.

## Comments students no longer get

- No comment passes on Perl::Critic's warnings. The old analyzer ran Perl::Critic with 14 policies on every `.pm` file in `lib/`, and gave each warning as `perl5.general.perlcritic`. Students can run Perl::Critic themselves.
  `sub hello () { 'Goodbye, Mars!'; }` got `perl5.general.perlcritic` with the description `Subroutine "hello" does not end with "return"`. Now it gets no comment.
  `return $a;` outside a `sort` got `perl5.general.perlcritic` with the description `Using $a or $b outside sort()`. Now it gets no comment.
