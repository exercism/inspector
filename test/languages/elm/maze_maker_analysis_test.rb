require_relative "stage_helper"

class ElmMazeMakerAnalysisTest < Minitest::Test
  include ElmAnalysis

  def slug = "maze-maker"

  def test_room_without_treasure
    assert_equal ["elm.maze-maker.room_use_treasure"], analyse("room =\n    Random.constant (Room Gold)")
    assert_empty analyse("room =\n    Random.map Room treasure")
  end

  def test_maze_without_its_generators
    assert_equal ["elm.maze-maker.maze_use_deadend_room_branch"],
      analyse("maze =\n    Random.uniform deadend [ room, Random.lazy (\\_ -> maze) ]")
  end

  def test_maze_without_recursion
    assert_equal ["elm.maze-maker.use_maze_recursively"], analyse("maze =\n    Random.uniform deadend [ room, branch other ]")
    assert_empty analyse("maze =\n    Random.uniform deadend [ room, branch (Random.lazy (\\_ -> maze)) ]")
  end

  def test_maze_of_depth_without_its_generators
    assert_equal ["elm.maze-maker.mazeOfDepth_use_deadend_room_branch"],
      analyse("mazeOfDepth depth =\n    if depth == 0 then deadend else branch (mazeOfDepth (depth - 1))")
  end

  def test_maze_of_depth_without_recursion
    assert_equal ["elm.maze-maker.use_mazeOfDepth_recursively"],
      analyse("mazeOfDepth depth =\n    if depth == 0 then deadend else Random.uniform room [ branch deadend ]")
    assert_empty analyse("mazeOfDepth depth =\n" \
                         "    if depth == 0 then Random.uniform deadend [ room ] else branch (mazeOfDepth (depth - 1))")
  end
end
