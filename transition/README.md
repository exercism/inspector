# How Rosetta differs from the tools it replaces

Rosetta replaces three tools:
- Track representers
- Track analyzer
- Our global snippet extractor

This `transition` folder explains any student-facing differences from those tools, so that the authors of the original tools can understand anything that's changed. In general, for this first version, we've aimed to keep things as close as possible, with the exceptions of:
- Fixing bugs
- Making global uncontroversial improvements

Each language has a subfolder here, which contains `representer.md` and `snippet.md`, and `analyzer.md` if the track had an analyzer or has an analysis now. If a track had no representer of its own, its `representer.md` compares Rosetta with Basic, the token-based representation that the track used before.

This file lists the differences that apply to every language.
Each language's files list only that language's own differences.

## Global Clanges

## Summary

- **Representer:** We strip comments and imports, normalise names, quote style, number spelling and grouping brackets.
- **Analyzer:** We've removed comments on failing solutions (never shown to students) and exemplar-matching celebratory comments (we'll do this globally at the website level instead).
- **Analyzer:** a solution can a single essential comment or several other comments comments (analyzers were split on this, but this was the desired original behaviour).
- **Analyzer:** only the solution's main file is analysed.
- **Snippet:** Comment are always removed.

### Representer

As a reminder, the purpose of representations is to group solutions that are materially the same in approach and technique. These can then have comments written applied to anyone that submits something in this pattern, and the comments should be about the approach/techniques. Representations are **not** intended to suggest that two solutions are **identical**. There might be valid feedback a mentor would give to one but not the other (e.g. we might normalised `x == false`, which could be better written as `!x` in a language), but we do not care about that from the perspective of representations - we care about the bigger picture of a solution. Because all solutions that reach this point pass the tests, we know that the student's code is functional, even if not fully optimal.

### Solutions that now share a representation

- Comments and blank lines make no difference to the representation.
  `x = 1 # the answer` and `x = 1` get one representation.
- Imports make no difference, because a solution that passes its tests has already loaded everything it needs.
  In Ruby, `require "set"` followed by `x = Set.new` and `x = Set.new` on its own were two representations. Now they're one.
- The names that the student chooses make no difference. Rosetta replaces every name defined by the solution with a placeholder, wherever the name appears, and a name defined elsewhere, such as a library method, keeps its name.
  `def f(a) = a` and `def g(b) = b` get one representation, and `xs.size` keeps `size`.
- In a language with several ways to quote a string, the quotes make no difference, and nor does an escape that stands for an ordinary character.
  In Ruby, `'you'` and `"you"` get one representation, and so do `"a\sb"` and `"a b"`.
- In a language with several ways to write a number, the spelling makes no difference, as long as the language reads both spellings as the same value of the same type.
  For example, in Ruby, `1_000`, `1000` and `0x3E8` get one representation, and `1000` and `1000.0` get two.
- Brackets that only group make no difference.
  In Ruby, `x = (a * b) + c` and `x = a * b + c` were two representations. Now they're one.
- The names and order of the files make no difference. Rosetta reads every file with the language's extension, apart from test and config files, and joins them in an order set by their code.
  A solution in `leap.rb` and `helper.rb` and the same code in `leap.rb` and `utils.rb` get one representation.
- Windows line endings make no difference.
  A file saved with `\r\n` line endings and the same file with `\n` line endings get one representation.

### Solutions that now get a representation

- If a solution doesn't parse, it gets a representation from our "Basic" representation. This is a fallback in case our parsers are buggy or out of date. It's a rare case, as solutions pass the tests to get to this point.

### Solutions that get no representation

- A solution gets no representation if its files hold more than 200 KB, its exercise files hold more than 500 KB, its code nests deeper than 1,000 levels, or none of its files is a source file of the language.
  The website then marks the submission as unrepresentable.

## Analyzer

### Comments students no longer get

- No comment fires only on a solution that fails its tests, because every solution that Rosetta analyses passes them.
  In JavaScript, a solution without the expected function got `javascript.general.no_method`. Now it gets no comment.
  Ruby's two-fer still gives three of these comments (see [ruby/analyzer.md](./ruby/analyzer.md)).
- No comment asks the student to match the exemplar or one expected shape.
  In JavaScript, a lasagna function that didn't match its one expected expression got `javascript.general.function_not_optimal`. Now it gets no comment.
- No comment celebrates a solution for matching the exemplar.
  In JavaScript, a solution identical to the exemplar got `javascript.general.exemplar`. Now it gets no comment.
- No comment passes on the output of a general linter that the student can run themselves.
  In Go, a file that `gofmt` would change got `go.general.gofmt_not_used`. Now it gets no comment.

### Comments that fire differently

- Every comment has a type: `essential`, `actionable`, `informative` or `celebratory`. If an old analyzer gave no types, the website showed every comment as informative.
  In Ruby, `ruby.leap.std_lib` had no type. Now it is `actionable`.
- A solution can get several comments. An essential comment ends the analysis, and the other types let it carry on.
  In Ruby, a two-fer solution indented with four spaces that builds the string with `+` got only `ruby.general.incorrect_indentation`. Now it also gets `ruby.two-fer.string_concatenation`.
- The analysis gives no status, such as approve, disapprove or refer to a mentor. The website no longer reads it.
  In Ruby, the exemplar of two-fer got the status `approve`. Now it gets only its comment.
- The analysis reads only the solution's main file. This is the first file listed in `files.solution` in the exercise's `.meta/config.json` that the student submitted, or else the student's first file.
- If the main file doesn't parse, the analysis gives the error `parse_error` and no comments.
  In Ruby, a two-fer solution with a syntax error got `ruby.general.no_target_module`. Now it gets `parse_error`.
- If the exercise has no analysis, the student gets no comments. If the track has no analysis at all, the analysis gives the error `not_supported`.

## Snippet

- The snippet leaves out every comment, wherever it is, including a comment at the end of a line of code. Snippet-extractor's rules for 25 of its 66 tracks only skipped the comments above the first line of code.
  In Ruby, `"One for #{name}, one for me." # interpolation` inside a method kept its comment. Now the snippet shows `"One for #{name}, one for me."`.
- A track with no rules of its own still loses its comments, which Rosetta finds with the track's Rouge lexer. Snippet-extractor showed the first lines of such a track's solutions unchanged.
  In D, which had no rules in snippet-extractor, a snippet started with the solution's `// Leap years.` comment and `module leap;` line. Now it starts at the first function.
