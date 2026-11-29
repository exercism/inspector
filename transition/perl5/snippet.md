# How Rosetta differs from the original snippet extractor for Perl

These are the Perl-specific changes:

- **The snippet leaves out every block of POD.** The original snippet extractor kept it. For example, the snippet for this file used to start at `=head1 NAME`, and now starts at `sub is_leap_year {`. POD is documentation, so the snippet treats it like a comment:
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
- **The snippet skips the whole of a statement at the top of the file**, such as an `our @EXPORT_OK` list over several lines. The original snippet extractor skipped only the statement's first line, so it showed the rest of the list. For example, the snippet for this file used to start at `  is_leap_year`, and now starts at `sub is_leap_year {`:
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

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
