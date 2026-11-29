# How Rosetta differs from the original snippet extractor for R

R has no changes of its own.
The first global change below applies to it. For example, the original snippet extractor kept the comment in `leap <- function(year) { # check the year`, and the snippet now shows `leap <- function(year) {`.

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
