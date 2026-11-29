# The analysis gives a student comments on their solution. Each exercise
# with comments has a class of checks in `analysis/`, such as
# `analysis/two_fer.rb`. docs/analysis.md explains how they run.
module Rosetta::Languages::Ruby::Analysis
  class Spec < Rosetta::Engine::Analysis
    # Bump the version whenever the comments on any solution could change.
    version 2
  end
end
