# How Rosetta differs from the tools it replaces

Rosetta replaces three tools for each track: the track's representer, its analyzer and `exercism/snippet-extractor`.
This folder says how each of Rosetta's outputs differs from the tool it replaces, so that maintainers can see what will change for their students.
Each language has a folder here, named after its folder in [`lib/rosetta/languages/`](../lib/rosetta/languages/), such as [`ruby/`](./ruby/).
The folder holds `representer.md` and `snippet.md`, and `analyzer.md` if the track had an analyzer or has an analysis now.
If a track had no representer of its own, its `representer.md` compares Rosetta with Basic, the token-based representation that the track used before.

This file lists the differences that apply to every language.
Each language's files list only that language's own differences.

## In short

- **Representer:** comments, imports, names, quote style, number spelling and grouping brackets no longer change a representation.
- **Representer:** a solution that doesn't parse still gets a representation, from Basic.
- **Analyzer:** comments only cover what helps a solution that passes its tests. Failing-only, exemplar-shape, exemplar-celebration and linter comments are gone.
- **Analyzer:** a solution can get several comments, each with a type. An essential comment ends the analysis.
- **Analyzer:** only the solution's main file is analysed.
- **Snippet:** every comment is removed, on every track.

## Representer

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
  In Ruby, `1_000`, `1000` and `0x3E8` get one representation, and `1000` and `1000.0` get two.
- Brackets that only group make no difference.
  In Ruby, `x = (a * b) + c` and `x = a * b + c` were two representations. Now they're one.
- The names and order of the files make no difference. Rosetta reads every file with the language's extension, apart from test and config files, and joins them in an order set by their code.
  A solution in `leap.rb` and `helper.rb` and the same code in `leap.rb` and `utils.rb` get one representation.
- Windows line endings make no difference.
  A file saved with `\r\n` line endings and the same file with `\n` line endings get one representation.

### Solutions that now get a representation

- If a solution doesn't parse, it gets Basic's representation, so it still shares a representation with the solutions that differ from it only in comments and spacing. Basic splits the code into tokens and renames nothing, and its representation starts with a line that says `basic`.
  In Ruby, a file that the grammar rejects, such as `def x(`, gets a representation that starts `basic`.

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
