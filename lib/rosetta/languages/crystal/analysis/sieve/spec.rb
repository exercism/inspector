# docs/analysis.md defines the helpers in this file.
# The exercise asks for the sieve to be built without division or modulo.
module Rosetta::Languages::Crystal::Analysis
  class Sieve < Common
    guard_avoids! "{{_}} % {{_}}", "{{_}} / {{_}}", "{{_}} // {{_}}", comment: "crystal.sieve.do_not_use_div_rem", type: :essential
  end
end
