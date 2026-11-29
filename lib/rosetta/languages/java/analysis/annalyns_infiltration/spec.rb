# docs/analysis.md defines the helpers in this file.
# The tests call AnnalynsInfiltration's canFastAttack, canSpy,
# canSignalPrisoner and canFreePrisoner. The exercise teaches booleans, so
# every check asks for boolean expressions in place of branches.
module Rosetta::Languages::Java::Analysis
  class AnnalynsInfiltration < Common
    guard_main_method!
    guard_print_statements!
    guard_avoids_if! comment: "java.annalyns-infiltration.avoid_if_statements", type: :essential
    guard_avoids! "return true;", "return false;",
      comment: "java.annalyns-infiltration.avoid_boolean_literal_returns", type: :essential
    guard_avoids! "{{_}} == true", "{{_}} == false", "true == {{_}}", "false == {{_}}",
      "{{_}} != true", "{{_}} != false", "true != {{_}}", "false != {{_}}",
      comment: "java.annalyns-infiltration.avoid_comparison_with_literal", type: :essential

    # `&&` binds tighter than `||`, so `a || (b && c)` needs no brackets.
    guard_avoids! "{{_}} || ({{_}} && {{_}})", "({{_}} && {{_}}) || {{_}}",
      comment: "java.annalyns-infiltration.some_parentheses_are_redundant", type: :informative
  end
end
