require_relative "stage_helper"

class ElixirGottaSnatchEmAllAnalysisTest < Minitest::Test
  include ElixirAnalysis

  GOOD = <<~ELIXIR.freeze
    def add_card(collection, card), do: {MapSet.member?(collection, card), MapSet.put(collection, card)}
    def trade_card(a, b, collection), do: {MapSet.member?(collection, a), collection |> MapSet.delete(a) |> MapSet.put(b)}
    def remove_duplicates(cards), do: cards |> MapSet.new() |> MapSet.to_list() |> Enum.sort()
    def extra_cards(a, b), do: a |> MapSet.difference(b) |> MapSet.size()
    def boring_cards(collections), do: collections |> Enum.reduce(&MapSet.intersection/2) |> MapSet.to_list() |> Enum.sort()
    def total_cards(collections), do: collections |> Enum.reduce(MapSet.new(), &MapSet.union/2) |> MapSet.size()
    def split_shiny_cards(cards), do: cards |> Enum.split_with(&String.starts_with?(&1, "Shiny")) |> sort()
  ELIXIR

  def test_the_expected_solution_gets_no_comment
    assert_empty analyse("#{GOOD}\ndefp sort({a, b}), do: {Enum.sort(a), Enum.sort(b)}")
  end

  {
    "add_card_use_mapset_member_and_put" => ["MapSet.put(collection, card)", "[card]"],
    "trade_card_use_mapset_member_put_and_delete" => ["MapSet.delete(a)", "List.delete(a)"],
    "remove_duplicates_use_mapset_new" => ["MapSet.new()", "Enum.uniq()"],
    "extra_cards_use_mapset_difference_and_size" => ["MapSet.size()", "Enum.count()"],
    "boring_cards_use_mapset_intersection" => ["&MapSet.intersection/2", "&keep/2"],
    "total_cards_use_mapset_union_and_size" => ["&MapSet.union/2", "&join/2"],
    "boring_cards_use_enum_reduce" => ["collections |> Enum.reduce(&MapSet.intersection/2)",
                                       "MapSet.intersection(hd(collections), hd(collections))"],
    "shiny_cards_use_string_starts_with" => ['String.starts_with?(&1, "Shiny")', 'shiny?(&1)']
  }.each do |key, (code, replacement)|
    define_method(:"test_#{key}") do
      assert_includes analyse("#{GOOD.sub(code, replacement)}\ndefp sort({a, b}), do: {Enum.sort(a), Enum.sort(b)}"),
        "elixir.gotta-snatch-em-all.#{key}"
    end
  end

  def test_remove_duplicates_with_uniq
    assert_equal ["elixir.gotta-snatch-em-all.remove_duplicates_do_not_use_enum_uniq"],
      analyse("def remove_duplicates(cards), do: cards |> MapSet.new() |> Enum.uniq() |> Enum.sort()")
  end

  def test_sorting
    assert_equal ["elixir.gotta-snatch-em-all.remove_duplicates_use_enum_sort"],
      analyse("def remove_duplicates(cards), do: cards |> MapSet.new() |> MapSet.to_list()")
    assert_equal ["elixir.gotta-snatch-em-all.shiny_cards_use_enum_sort"],
      analyse('def split_shiny_cards(cards), do: Enum.split_with(cards, &String.starts_with?(&1, "Shiny"))')
  end

  private
  def analyse(body) = comments("gotta-snatch-em-all", "defmodule GottaSnatchEmAll do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
