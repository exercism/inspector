# docs/analysis.md defines the helpers in this file.
# The tests call Gigasecond.Add with a moment.
module Rosetta::Languages::CSharp::Analysis
  class Gigasecond < Common
    guard_avoids! "new DateTime({{_}})", comment: "csharp.gigasecond.do_not_create_datetime", type: :essential
    guard_general_idioms!

    def call
      check_for_add_seconds!
      check_for_math_pow!
      check_for_number_written_out!
    end

    private
    ### Checks ###

    # A gigasecond is a number of seconds, so `AddSeconds` says what the
    # solution adds.
    def check_for_add_seconds!
      actionable!("csharp.gigasecond.use_add_seconds") if !adds_seconds? || adds_days?
    end

    # Math.Pow(10, 9)  ->  1e9
    def check_for_math_pow!
      informative!("csharp.gigasecond.use_1e9_not_math_pow", value: "Math.Pow(10, 9)") if contains?(tree, "Math.Pow(10, 9)")
    end

    # The analysis's tree holds each number as its value, so this check reads
    # the number's digits from the source.
    # AddSeconds(1000000000)  ->  AddSeconds(1e9)
    def check_for_number_written_out!
      digits = source[/\bAddSeconds\(\s*(\d+)\s*\)/, 1]
      informative!("csharp.gigasecond.use_1e9_or_digit_separator", value: digits) if digits
    end

    ### Questions ###

    def adds_seconds? = contains?(tree, "{{_}}.AddSeconds({{_}})")
    def adds_days? = contains?(tree, "{{_}}.AddDays({{_}})")
  end
end
