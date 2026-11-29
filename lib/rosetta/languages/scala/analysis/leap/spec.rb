# docs/analysis.md defines the helpers in this file.
# The tests call Leap.leapYear with a year, and one Boolean expression gives
# the answer:
#
#   def leapYear(year: Int): Boolean = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0)
module Rosetta::Languages::Scala::Analysis
  class Leap < Common
    guard_return_type! "leapYear"
    guard_unnecessary_return!
    guard_main_function!
    guard_console_writes!
    guard_avoids_nodes! :if_expression, :match_expression, comment: "scala.leap.no_conditionals"
    guard_avoids_nodes! :for_expression, :while_expression, :do_while_expression, comment: "scala.leap.no_loops"

    # The exercise asks for the rule itself, so a library's answer doesn't count.
    guard_avoids_names! "LocalDate", "Year", "GregorianCalendar", comment: "scala.leap.no_date_api_call"
  end
end
