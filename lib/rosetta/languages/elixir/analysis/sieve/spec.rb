# docs/analysis.md defines the helpers in this file.
# The exercise asks for the sieve to cross out multiples, with no division.
module Rosetta::Languages::Elixir::Analysis
  class Sieve < Common
    guard_avoids! "rem({{...}})", "div({{...}})", "Kernel.rem", "Kernel.div", "Integer.{{_}}", "Float.{{_}}", ":math.{{_}}",
      comment: "elixir.sieve.do_not_use_div_rem", type: :essential
    guard_common_checks!

    # The `/` of a capture, such as `&div/2`, isn't a division.
    def call
      essential!("elixir.sieve.do_not_use_div_rem") if count(tree, "{{_}} / {{_}}") > count(tree, "&{{_}}/{{_}}")
    end
  end
end
