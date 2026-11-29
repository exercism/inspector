# docs/analysis.md defines the helpers in this file.
# The sieve finds primes by crossing out multiples, so the exercise asks
# for no division.
module Rosetta::Languages::Elm::Analysis
  class Sieve < Common
    guard_avoids! "{{...}} // {{...}}", "(//)", "{{...}} / {{...}}", "(/)", "modBy", "remainderBy",
                  comment: "elm.sieve.do_not_use_division_or_modulo",
                  type: :essential
  end
end
