# The analysis gives a student comments on their solution. Each exercise
# with comments has a folder in `analysis/`, such as `analysis/reverse_string/`.
# docs/analysis.md explains how they run.
module Rosetta::Languages::Bash::Analysis
  class Spec < Rosetta::Engine::Analysis
    # Bump the version whenever the comments on any solution could change.
    version 1
  end
end
