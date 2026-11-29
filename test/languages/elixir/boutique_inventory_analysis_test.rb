require_relative "stage_helper"

class ElixirBoutiqueInventoryAnalysisTest < Minitest::Test
  include ElixirAnalysis

  def test_the_enum_functions_get_no_comment
    assert_empty analyse(<<~ELIXIR)
      def sort_by_price(inventory), do: Enum.sort_by(inventory, & &1.price)
      def with_missing_price(inventory), do: Enum.filter(inventory, &is_nil(&1.price))
      def update_names(inventory, old, new), do: Enum.map(inventory, &rename(&1, old, new))
      def increase_quantity(item, count), do: Map.update!(item, :quantity_by_size, &grow(&1, count))
      def total_quantity(item), do: Enum.reduce(item.quantity_by_size, 0, fn {_, n}, sum -> n + sum end)
      defp rename(item, old, new), do: %{item | name: String.replace(item.name, old, new)}
      defp grow(sizes, count), do: Enum.into(sizes, %{}, fn {size, n} -> {size, n + count} end)
    ELIXIR
  end

  def test_sort_by_price_without_sort_by
    assert_equal ["elixir.boutique-inventory.use_enum_sort_by"],
      analyse("def sort_by_price(inventory), do: Enum.sort(inventory, &(&1.price <= &2.price))")
  end

  def test_with_missing_price_without_filter_or_reject
    assert_equal ["elixir.boutique-inventory.use_enum_filter_or_enum_reject"],
      analyse("def with_missing_price(inventory), do: for(item <- inventory, is_nil(item.price), do: item)")
    assert_empty analyse("def with_missing_price(inventory), do: Enum.reject(inventory, & &1.price)")
  end

  def test_update_names_without_map
    assert_equal ["elixir.boutique-inventory.use_enum_map"],
      analyse("def update_names(inventory, old, new), do: for(item <- inventory, do: {item, old, new})")
  end

  def test_increase_quantity_with_map
    assert_equal ["elixir.boutique-inventory.increase_quantity_best_function_choice"],
      analyse("def increase_quantity(item, count), do: Enum.map(item, &{&1, count})")
    assert_equal ["elixir.boutique-inventory.increase_quantity_best_function_choice"],
      analyse("def increase_quantity(item, count), do: Map.new(Enum.map(item, &{&1, count}))")
    assert_empty analyse("def increase_quantity(item, count), do: Map.new(item, &{&1, count})")
  end

  def test_total_quantity_without_reduce
    assert_equal ["elixir.boutique-inventory.use_enum_reduce"], analyse("def total_quantity(item), do: Enum.sum(Map.values(item))")
  end

  private
  def analyse(body) = comments("boutique-inventory", "defmodule BoutiqueInventory do\n#{body.gsub(/^(?=.)/, '  ')}\nend\n")
end
