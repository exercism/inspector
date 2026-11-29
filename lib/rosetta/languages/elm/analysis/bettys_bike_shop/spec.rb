# docs/analysis.md defines the helpers in this file.
# The exercise teaches type signatures and importing modules. Elm imports
# `String` by default, so the exercise asks for the import to practise it.
module Rosetta::Languages::Elm::Analysis
  class BettysBikeShop < Common
    guard_requires! "import String",
                    "import String as {{_}}",
                    "import String exposing ({{...}})",
                    "import String exposing (..)",
                    "import String as {{_}} exposing ({{...}})",
                    "import String as {{_}} exposing (..)",
                    comment: "elm.bettys-bike-shop.import_string",
                    type: :essential

    def call
      check_signatures!
    end

    private
    ### Checks ###

    def check_signatures!
      essential!("elm.bettys-bike-shop.use_signature") if all_functions.any? { |function| !signature_of(function_name(function)) }
    end
  end
end
