# How Rosetta differs from the original Uiua analyzer

The original analyzer had no rules for any exercise. It ran each solution file with the Uiua interpreter, and passed on each Warning, Advice and Style message as a `uiua.general.generic_message` comment.
Students can see these messages when they run Uiua themselves, so Rosetta no longer passes them on, and has no Uiua analysis yet.

For example, `Image ← ⊞+⟜∘÷⊃∘⇡100` used to get `uiua.general.generic_message` with the message ``Style: Prefer `⟜` over `⊃∘` for clarity``, and `Logo ← ☇ 0` used to get it with a warning that `☇` is deprecated. Now neither gets a comment.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Linter output is removed.
- A track with no analysis gets the error `not_supported`, which Uiua now does.
