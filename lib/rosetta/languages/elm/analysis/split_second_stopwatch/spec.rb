# docs/analysis.md defines the helpers in this file.
# The exercise asks for `Stopwatch` as an opaque type, which other modules
# can use but can't look inside. The tests can't tell, because they only
# use the module's functions.
module Rosetta::Languages::Elm::Analysis
  class SplitSecondStopwatch < Common
    guard_avoids! "type alias Stopwatch = {{_}}", comment: "elm.split-second-stopwatch.no_stopwatch_type_alias", type: :essential

    def call
      check_for_exposed_constructors!
    end

    private
    ### Checks ###

    # Ask for `exposing (Stopwatch)` in place of `exposing (Stopwatch(..))`.
    # A module that exposes everything, with `exposing (..)`, is left to a
    # mentor.
    def check_for_exposed_constructors!
      essential!("elm.split-second-stopwatch.no_stopwatch_export_all") if exposes_constructors?("Stopwatch")
    end

    ### Questions ###

    def exposes_constructors?(type)
      exposed = Array(tree.children.find { |node| node.type == "module_declaration" }&.[](:exposing)&.children)
      exposed.any? do |item|
        item.type == "exposed_type" && item.children.first.text == type && item.children.any? do |child|
          child.type == "exposed_union_constructors"
        end
      end
    end
  end
end
