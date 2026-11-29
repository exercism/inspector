# docs/analysis.md defines the helpers in this file.
# The exercise teaches tuples.
module Rosetta::Languages::Elm::Analysis
  class TisburyTreasureHunt < Common
    guard_requires! "placeLocationToTreasureLocation",
                    in: "treasureLocationMatchesPlaceLocation",
                    comment: "elm.tisbury-treasure-hunt.use_placeLocationToTreasureLocation",
                    type: :essential
    guard_requires! "Tuple.second", in: "countPlaceTreasures", comment: "elm.tisbury-treasure-hunt.use_tuple_second"

    def call
      check_for_tuple_in_case!
    end

    private
    ### Checks ###

    # Ask for a `case` on a tuple, such as `case ( place, treasure ) of`.
    def check_for_tuple_in_case!
      function = function_named("specialCaseSwapPossible")
      return unless function

      essential!("elm.tisbury-treasure-hunt.use_tuple_in_case") unless destructures?(function, :case, :tuple)
    end
  end
end
