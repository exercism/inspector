require_relative "stage_helper"

class ElixirTakeANumberDeluxeAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    use GenServer
    @impl GenServer
    def init(state), do: {:ok, state}
    @impl true
    def handle_call(:report, _, state), do: {:reply, state, state}
    def handle_call(_, _, state), do: {:reply, :error, state}
  ELIXIR

  def test_annotated_callbacks_get_no_comment
    assert_empty analyse(GOOD)
  end

  def test_no_genserver
    assert_equal ["elixir.take-a-number-deluxe.use_genserver"], analyse(GOOD.sub("use GenServer\n", ""))
  end

  def test_a_callback_without_impl
    assert_equal ["elixir.take-a-number-deluxe.annotate_impl_genserver"], analyse(GOOD.sub("@impl GenServer\n", ""))
  end

  private
  def analyse(body) = comments("take-a-number-deluxe", "defmodule TakeANumberDeluxe do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
