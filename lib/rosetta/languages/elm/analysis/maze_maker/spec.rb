# docs/analysis.md defines the helpers in this file.
# The exercise builds random mazes from the smaller generators, and builds
# the mazes by recursion.
module Rosetta::Languages::Elm::Analysis
  class MazeMaker < Common
    guard_requires! "treasure", in: "room", comment: "elm.maze-maker.room_use_treasure", type: :essential
    guard_requires_each! "deadend", "room", "branch",
                         in: "maze",
                         comment: "elm.maze-maker.maze_use_deadend_room_branch",
                         type: :essential
    guard_requires! "maze", in: "maze", comment: "elm.maze-maker.use_maze_recursively", type: :essential
    guard_requires_each! "deadend", "room", "branch",
                         in: "mazeOfDepth",
                         comment: "elm.maze-maker.mazeOfDepth_use_deadend_room_branch",
                         type: :essential
    guard_requires! "mazeOfDepth", in: "mazeOfDepth", comment: "elm.maze-maker.use_mazeOfDepth_recursively", type: :essential
  end
end
