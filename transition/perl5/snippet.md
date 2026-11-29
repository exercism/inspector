Rosetta replaces `exercism/snippet-extractor` for Perl.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet leaves out every block of POD, wherever it is.
- The snippet skips a whole statement at the top of the file, such as an `our @EXPORT_OK` list over several lines.

## What the snippet leaves out

- The snippet leaves out every block of POD. Snippet-extractor kept it.
  For this file, the snippet started at `=head1 NAME`. Now it starts at `sub is_leap_year {`:
  ```perl
  package Leap;

  =head1 NAME

  Leap

  =cut

  sub is_leap_year {
    my ($year) = @_;
    return $year % 4 == 0;
  }
  ```
- The snippet skips the whole of a statement at the top of the file, such as an `our @EXPORT_OK` list over several lines. Snippet-extractor skipped only the line that starts the statement, so it showed the rest of the list.
  For this file, the snippet started at `  is_leap_year` and `>;`. Now it starts at `sub is_leap_year {`:
  ```perl
  package Leap;
  use Exporter qw<import>;
  our @EXPORT_OK = qw<
    is_leap_year
  >;

  sub is_leap_year {
    my ($year) = @_;
    return $year % 4 == 0;
  }
  ```
