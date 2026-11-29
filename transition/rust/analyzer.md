# How Rosetta differs from the original Rust analyzer

The original analyzer ran clippy on each solution, and passed on each warning it found as an informative `rust.general.clippy` comment.
Students can run clippy themselves, so Rosetta no longer passes its warnings on, and has no Rust analysis yet.

For example, this function used to get `rust.general.clippy` with clippy's `needless_return` warning. Now it gets no comment:

```rust
pub fn is_leap_year(year: u64) -> bool {
    return year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
}
```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Linter output is removed.
- A track with no analysis gets the error `not_supported`, which Rust now does.
