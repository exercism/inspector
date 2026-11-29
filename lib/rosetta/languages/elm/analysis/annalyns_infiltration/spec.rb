# docs/analysis.md defines the helpers in this file.
# The exercise teaches the boolean operators, so each function asks for one.
module Rosetta::Languages::Elm::Analysis
  class AnnalynsInfiltration < Common
    guard_requires! "not",
                    in: "canFastAttack",
                    comment: "elm.annalyns-infiltration.use_bool_operators",
                    type: :essential
    guard_requires! "{{...}} || {{...}}", "(||)",
                    in: "canSpy",
                    comment: "elm.annalyns-infiltration.use_bool_operators",
                    type: :essential
    guard_requires! "{{...}} || {{...}}", "(||)", "{{...}} && {{...}}", "(&&)",
                    in: "canSignalPrisoner",
                    comment: "elm.annalyns-infiltration.use_bool_operators",
                    type: :essential
    guard_requires! "{{...}} || {{...}}", "(||)", "{{...}} && {{...}}", "(&&)",
                    in: "canFreePrisoner",
                    comment: "elm.annalyns-infiltration.use_bool_operators",
                    type: :essential
  end
end
