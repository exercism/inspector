require_relative "toy_language"

class ExtractCommentsTest < Minitest::Test
  include ToyLanguage::Trees

  def test_takes_out_every_node_of_the_comment_types
    tree = node(:program, node(:comment, leaf("a")), node(:call, node(:doc_comment, leaf("b"))), leaf("x"))
    assert_equal "(program\n  (call) x)", write(Rosetta::Engine::ExtractComments.(tree, %w[comment doc_comment]))
  end

  def test_keeps_the_text_of_each_comment_on_the_root
    tree = node(:program, node(:comment, leaf("# a")), node(:call, node(:doc_comment, leaf("# b"))), leaf("x"))
    assert_equal ["# a", "# b"], Rosetta::Engine::ExtractComments.(tree, %w[comment doc_comment]).comments
  end

  def test_leaves_the_tree_alone_with_no_comment_types
    tree = node(:program, node(:comment))
    assert_equal "(program\n  (comment))", write(Rosetta::Engine::ExtractComments.(tree, []))
    assert_empty tree.comments
  end

  private
  def write(tree) = Rosetta::Engine::Serialize.(tree)
end
