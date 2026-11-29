# How Rosetta differs from the original Ruby analyzer

Rosetta now analyses six Ruby exercises in detail.
The original analyzer covered four of them (two-fer, leap, high-scores and acronym), and two are new (lasagna and assembly-line).
Every other Ruby exercise now gets three general comments (see "Every other exercise" below).

## Two-fer

### Changes

There are two new essential comments, which don't have any text yet:

- `ruby.two-fer.unexpected_conditional` fires on more than one conditional, or a conditional that doesn't test the parameter, such as `name = "you" if name.nil?` followed by `name = "you" if name.empty?`.
- `ruby.two-fer.unexpected_reassignment` fires on more than one `||=`, or an `||=` that doesn't give the parameter "you", such as `person = name` followed by `person ||= "you"`.

The following comments have changed type (the original analyzer gave no types, so the website showed every comment as informative):

- Essential: `ruby.general.no_target_module`, `ruby.general.no_target_method` and `ruby.two-fer.missing_default_param`.
- Actionable: `ruby.two-fer.splat_args`, `ruby.two-fer.string_concatenation`, `ruby.two-fer.incorrect_default_param`, `ruby.two-fer.reassigning_param`, `ruby.general.explicit_return` and `ruby.general.incorrect_indentation`.

`ruby.two-fer.missing_default_param` now also appears after `ruby.two-fer.splat_args`, so `def self.two_fer(*names)` gets both.

Two-fer still has three comments that only fire on failing code: `ruby.general.no_target_module`, `ruby.general.no_target_method` and `ruby.two-fer.missing_default_param`.

### Fixes

The following comments now fire on more solutions:

- `ruby.general.explicit_return` now checks every solution, including a `return` at the end of each branch of a final `if`. The original analyzer only checked methods with one statement. For example, this method used to get only `ruby.two-fer.incorrect_default_param`, and now gets `ruby.general.explicit_return` too:
  ```ruby
  def self.two_fer(name = nil)
    if name.nil?
      return "One for you, one for me."
    else
      return "One for #{name}, one for me."
    end
  end
  ```
- `ruby.general.incorrect_indentation` now checks every solution, and counts tabs as wrong. The original analyzer only checked methods with one statement, and only counted spaces, so it accepted any file indented with tabs.
- The comments on how the string is built (`string_interpolation`, `string_concatenation`, `kernel_format` and `string_format`) now need a method with one statement, even if it's split over two lines. The original analyzer needed the body to be on one line. For example, this method used to get no comment, and now gets `ruby.two-fer.string_concatenation`:
  ```ruby
  def self.two_fer(name = "you")
    "One for " + name +
    ", one for me."
  end
  ```
- `ruby.two-fer.incorrect_default_param` now fires on a ternary that tests the parameter, such as `name == "you" ? "One for you, one for me." : "One for #{name}, one for me."`. The original analyzer crashed on it.

## Leap

### Changes

`ruby.leap.std_lib` is now actionable. Nothing else has changed.

## High-scores

### Changes

- `ruby.high-scores.attr_reader` now also appears after `ruby.general.incorrect_indentation`. The original analyzer stopped at the indentation comment.
- `ruby.high-scores.attr_reader` and `ruby.general.incorrect_indentation` are now actionable.

### Fixes

`ruby.general.incorrect_indentation` now checks every solution with the five methods and one more member, such as `attr_reader :scores` or `attr_accessor :scores`. The original analyzer only checked the two shapes it approved. For example, a solution indented with four spaces that uses `attr_accessor :scores` used to get no comment, and now gets this one.

### Regressions

`ruby.high-scores.attr_reader` now fires on fewer solutions, because `initialize` must be exactly `@scores = scores`. The original analyzer only compared its first two lines, so a solution that also set `@count = scores.size` used to get the comment, and now doesn't. Rosetta only comments on the shape the original analyzer approved, and leaves the others to a mentor.

## Acronym

### Changes

`ruby.acronym.block_syntax.shorthand` is informative, and it has no text yet (the original analyzer's comment had none either).

### Regressions

`ruby.acronym.block_syntax.shorthand` now fires on fewer solutions. It needs a method with one statement that calls `tr` on the method's own parameter, so this method used to get the comment, and now doesn't. Rosetta looks for one exact shape here, and leaves the others to a mentor:

```ruby
def self.abbreviate(phrase)
  words = phrase
  words.tr("-", " ").split.map { |word| word.chr }.join.upcase
end
```

## Lasagna

### Changes

Lasagna is new. It has five comments:

- `ruby.general.explicit_return` (actionable) for a method that ends with `return`.
- `ruby.general.leftover_scaffolding` (actionable) for a `# raise` comment, a `debug` call, or code outside the class other than a `require`.
- `ruby.general.self_before_method_call` (informative) for a call such as `self.preparation_time_in_minutes(layers)`.
- `ruby.general.reuse_method` (actionable) if `total_time_in_minutes` doesn't call `preparation_time_in_minutes`.
- `ruby.general.magic_number` (actionable) if `preparation_time_in_minutes` uses the number 2.

For example, this solution gets every one of them apart from `ruby.general.reuse_method`:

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

## Assembly-line

### Changes

Assembly-line is new. It has the same five comments as lasagna:

- `ruby.general.explicit_return`, `ruby.general.leftover_scaffolding` and `ruby.general.self_before_method_call`, as above.
- `ruby.general.reuse_method` if `working_items_per_minute` doesn't call `production_rate_per_hour`.
- `ruby.general.magic_number` if any method uses the number 221.

For example, `(@speed * 221 * 0.9 / 60).floor` in `working_items_per_minute` gets both `ruby.general.reuse_method` and `ruby.general.magic_number`.

## Every other exercise

### Changes

Every Ruby exercise without its own analysis above now gets three comments, which the original analyzer never gave on these exercises:

- `ruby.general.explicit_return` (actionable) for a method that ends with `return`, including a `return` at the end of each branch of a final `if`.
- `ruby.general.leftover_scaffolding` (actionable) for a `# raise` comment, a `debug` call, or code outside the class other than a `require`.
- `ruby.general.self_before_method_call` (informative) for a call such as `self.helper(x)`. A setter such as `self.name = x`, and `self.class`, need `self`, so they don't count.

For example, in resistor-color-duo, this solution gets `ruby.general.explicit_return` and `ruby.general.leftover_scaffolding`:

```ruby
module ResistorColorDuo
  COLORS = %w[black brown red orange yellow green blue violet grey white].freeze

  def self.value(colors)
    return colors.first(2).map { |color| COLORS.index(color) }.join.to_i
  end
end

p ResistorColorDuo.value(["brown", "black"])
```

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#analyzer) for full details):

- Comments that only fire on failing code are removed (apart from the three in two-fer above).
- Exemplar celebrations are removed. The website will do these for every track.
- A solution can get several comments. An essential comment ends the analysis.
- Every comment has a type.
- Only the main file is analysed, and a file that doesn't parse gets `parse_error`.
