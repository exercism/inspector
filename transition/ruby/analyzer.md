Rosetta replaces `exercism/ruby-analyzer` for Ruby.
[The README](../README.md#analyzer) lists the differences that apply to every language.

- Lasagna and assembly-line now get comments. Two-fer, leap, high-scores and acronym keep theirs.
- A solution can get several comments, such as an explicit `return` and a string-building comment together.
- Two-fer checks every solution for an explicit `return` and for indentation, not only one-line methods. Tabs count as wrong indentation.
- High-scores comments on more shapes of solution, and acronym's `shorthand` needs the method's own parameter.
- Two-fer gives two new essential comments for conditionals and `||=` it doesn't recognise. Their text isn't written yet.
Rosetta analyses two-fer, leap, high-scores, acronym, lasagna and assembly-line. The old analyzer covered the first four.
[`test/golden/ruby/ANALYSIS_DIFFERENCES.md`](../../test/golden/ruby/ANALYSIS_DIFFERENCES.md) compares the two on real solutions of those four exercises.

Two-fer still gives three comments that only fire on a failing solution: `ruby.general.no_target_module`, `ruby.general.no_target_method` and `ruby.two-fer.missing_default_param`.
They are essential, so each one ends the analysis.

## Comments that fire differently

- Each comment has a type. The three comments above, `ruby.two-fer.unexpected_conditional` and `ruby.two-fer.unexpected_reassignment` are essential. `ruby.two-fer.string_interpolation`, `ruby.two-fer.kernel_format`, `ruby.two-fer.string_format`, `ruby.acronym.block_syntax.shorthand` and `ruby.general.self_before_method_call` are informative. The others are actionable.
  `ruby.two-fer.string_concatenation` had no type, so the website showed it as informative. Now it is actionable.
- Two-fer checks every solution for an explicit `return` at the end of a method, including a `return` at the end of each branch of a final `if`. The old analyzer only checked the solutions with one statement.
  This method got only `ruby.two-fer.incorrect_default_param`. Now it also gets `ruby.general.explicit_return`:
  ```ruby
  def self.two_fer(name = nil)
    if name.nil?
      return "One for you, one for me."
    else
      return "One for #{name}, one for me."
    end
  end
  ```
- Two-fer checks the indentation of every solution, and a file indented with tabs gets `ruby.general.incorrect_indentation`. The old analyzer only checked the solutions with one statement, and only counted spaces, so it accepted any file indented with tabs.
  The exemplar indented with tabs got only `ruby.two-fer.string_interpolation`. Now it also gets `ruby.general.incorrect_indentation`.
- A two-fer solution with `*` before its parameter gets `ruby.two-fer.missing_default_param` after `ruby.two-fer.splat_args`.
  `def self.two_fer(*names)` got only `ruby.two-fer.splat_args`. Now it gets both.
- Two-fer's comments on how the string is built need a method with one statement. The old analyzer needed a method body on one line.
  This method got no comment. Now it gets `ruby.two-fer.string_concatenation`:
  ```ruby
  def self.two_fer(name = "you")
    "One for " + name +
    ", one for me."
  end
  ```
- A two-fer method with "you" as the default and a ternary on the parameter gets `ruby.two-fer.incorrect_default_param`. The old analyzer crashed on it.
  `name == "you" ? "One for you, one for me." : "One for #{name}, one for me."` got no comment. Now it gets `ruby.two-fer.incorrect_default_param`.
- High-scores checks the indentation of every solution with the five methods and one more member, such as `attr_reader :scores` or `attr_accessor :scores`, and gives `ruby.high-scores.attr_reader` after it. The old analyzer only checked the two solutions it approved, and stopped at the indentation comment.
  A solution indented with four spaces that writes `def scores` by hand got only `ruby.general.incorrect_indentation`. Now it also gets `ruby.high-scores.attr_reader`.
  A solution indented with four spaces that uses `attr_accessor :scores` got no comment. Now it gets `ruby.general.incorrect_indentation`.
- High-scores' `initialize` must be exactly `@scores = scores`. The old analyzer only compared its first two lines.
  A solution that writes `def scores` by hand and adds `@count = scores.size` to `initialize` got `ruby.high-scores.attr_reader`. Now it gets no comment.
- Acronym's `ruby.acronym.block_syntax.shorthand` needs the method to have one statement, which calls `tr` on the method's parameter. The old analyzer accepted any local variable.
  This method got `ruby.acronym.block_syntax.shorthand`. Now it gets no comment:
  ```ruby
  def self.abbreviate(phrase)
    words = phrase
    words.tr("-", " ").split.map { |word| word.chr }.join.upcase
  end
  ```

## Comments students now get that they didn't before

- A two-fer solution with more than one conditional, or a conditional that doesn't test the parameter, gets the essential `ruby.two-fer.unexpected_conditional`. The old analyzer gave it no comment. `analysis/two_fer/comments/` has no text for this key.
  A method with `name = "you" if name.nil?` and `name = "you" if name.empty?` got no comment. Now it gets `ruby.two-fer.unexpected_conditional`.
- A two-fer solution with more than one `||=`, or one that doesn't give the parameter "you", gets the essential `ruby.two-fer.unexpected_reassignment`. The old analyzer gave it no comment. `analysis/two_fer/comments/` has no text for this key.
  A method with `person = name` and `person ||= "you"` got no comment. Now it gets `ruby.two-fer.unexpected_reassignment`.
- Lasagna and assembly-line have analyses, and the old analyzer had none for them. Both give `ruby.general.explicit_return` for a method that ends with `return`, `ruby.general.leftover_scaffolding` for a `# raise` comment, a `debug` call or code outside the class, and the informative `ruby.general.self_before_method_call` for a call such as `self.preparation_time_in_minutes(layers)`.
  This lasagna solution now gets `ruby.general.explicit_return`, `ruby.general.leftover_scaffolding`, `ruby.general.self_before_method_call` and `ruby.general.magic_number` with `number: 2`:
  ```ruby
  class Lasagna
    EXPECTED_MINUTES_IN_OVEN = 40

    def remaining_minutes_in_oven(actual_minutes_in_oven)
      return EXPECTED_MINUTES_IN_OVEN - actual_minutes_in_oven
    end

    def preparation_time_in_minutes(layers)
      layers * 2
    end

    def total_time_in_minutes(number_of_layers:, actual_minutes_in_oven:)
      self.preparation_time_in_minutes(number_of_layers) + actual_minutes_in_oven
    end
  end

  puts Lasagna.new.remaining_minutes_in_oven(30)
  ```
- Lasagna gives `ruby.general.reuse_method` if `total_time_in_minutes` doesn't call `preparation_time_in_minutes`, and `ruby.general.magic_number` if `preparation_time_in_minutes` uses the number 2.
  `number_of_layers * PREPARATION_MINUTES_PER_LAYER + actual_minutes_in_oven` in `total_time_in_minutes` now gets `ruby.general.reuse_method` with `method: "total_time_in_minutes"` and `helper: "preparation_time_in_minutes"`.
- Assembly-line gives `ruby.general.reuse_method` if `working_items_per_minute` doesn't call `production_rate_per_hour`, and `ruby.general.magic_number` if any method uses the number 221.
  `(@speed * 221 * 0.9 / 60).floor` in `working_items_per_minute` now gets `ruby.general.reuse_method` with `method: "working_items_per_minute"` and `helper: "production_rate_per_hour"`, and `ruby.general.magic_number` with `number: 221`.
