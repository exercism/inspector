# docs/analysis.md defines the helpers in this file.
# The tests call Twofer.twofer with a name and without one, so a default
# value of "you" and string interpolation give the whole answer:
#
#   def twofer(name: String = "you"): String = s"One for $name, one for me."
module Rosetta::Languages::Scala::Analysis
  class TwoFer < Common
    guard_return_type! "twofer"
    guard_unnecessary_return!
    guard_main_function!
    guard_console_writes!
    guard_avoids_nodes! :if_expression, :match_expression, comment: "scala.two-fer.no_conditionals"
    guard_avoids_nodes! :for_expression, :while_expression, :do_while_expression, comment: "scala.two-fer.no_loops"
    guard_avoids_strings! "Alice", "Bob", comment: "scala.general.hard_coded_test_cases"

    # A second `twofer` with no parameters, in place of a default value.
    guard_avoids! "def twofer() = {{_}}", "def twofer() : {{_}} = {{_}}", "def twofer = {{_}}", "def twofer : {{_}} = {{_}}",
                  comment: "scala.general.unnecessary_function"

    def call
      actionable!("scala.two-fer.no_default_param") unless defaults.include?("you")
      actionable!("scala.two-fer.empty_default_param") if defaults.include?("")
      actionable!("scala.general.use_string_interpolate") unless interpolates?
    end

    private
    def defaults = default_values("twofer").select(&:quoted).map(&:text)
    def interpolates? = nodes(tree).any? { |node| node.type == "interpolated_string_expression" }
  end
end
