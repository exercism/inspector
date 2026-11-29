require_relative "stage_helper"

class JavaScriptGigasecondAnalysisTest < Minitest::Test
  include JavaScriptAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("const GIGASECOND_IN_MS = 10 ** 12;\n\n" \
                         "export const gigasecond = (date) => new Date(date.getTime() + GIGASECOND_IN_MS);")
  end

  def test_value_of
    source = "const GIGASECOND = 1e12;\nexport const gigasecond = (date) => new Date(date.valueOf() + GIGASECOND);"
    assert_equal ["javascript.gigasecond.dont_use_date_value"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_extra_parameters
    assert_equal ["javascript.gigasecond.signature_not_optimal"],
      analyse("const GIGASECOND = 1e12;\nexport const gigasecond = (date, seconds = 1) => new Date(date.getTime() + GIGASECOND);")
  end

  def test_a_large_number_written_out
    assert_equal [["javascript.gigasecond.prefer_number_comprehension", { literal: "1000000000000" }]],
      analyse("const GIGASECOND = 1000000000000;\nexport const gigasecond = (date) => new Date(date.getTime() + GIGASECOND);")
    assert_equal [["javascript.gigasecond.prefer_number_comprehension", { literal: "1000000000 * 1000" }]],
      analyse("export const gigasecond = (date) => new Date(date.getTime() + 1000000000 * 1000);")
    assert_empty analyse("const GIGASECOND = 1e9 * 1e3;\n" \
                         "export const gigasecond = (date) => new Date(date.getTime() + GIGASECOND);")
  end

  def test_a_constant_declared_with_let
    assert_equal [["javascript.general.prefer_const_over_let_and_var", { kind: "let", name: "GIGASECOND" }]],
      analyse("let GIGASECOND = 1e12;\nexport const gigasecond = (date) => new Date(date.getTime() + GIGASECOND);")
    assert_empty analyse("const GIGASECOND = 1e12;\n" \
                         "export function gigasecond(date) {\n  let ms = date.getTime();\n  return new Date(ms + GIGASECOND);\n}")
  end

  def test_date_parse
    source = "const GIGASECOND = 1e12;\nexport const gigasecond = (date) => new Date(Date.parse(date) + GIGASECOND);"
    assert_equal [["javascript.gigasecond.dont_use_date_parse", { "parameter.name": "date" }]], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_set_seconds_changes_the_input
    assert_equal ["javascript.gigasecond.prefer_side_effect_free_date"],
      analyse("export function gigasecond(date) {\n  date.setSeconds(date.getSeconds() + 1e9);\n  return date;\n}")
    assert_empty analyse("const GIGASECOND = 1e12;\nexport function gigasecond(date) {\n  const later = new Date(date.getTime());\n" \
                         "  later.setTime(later.getTime() + GIGASECOND);\n  return later;\n}")
  end

  def test_get_seconds
    source = "export function gigasecond(date) {\n  const later = new Date(date);\n" \
             "  later.setSeconds(date.getSeconds() + 1e9);\n  return later;\n}"
    assert_equal ["javascript.gigasecond.dont_use_get_seconds"], analyse(source)
    assert_equal ["essential"], types(source)
  end

  def test_a_gigasecond_in_the_function
    top_level = ["javascript.gigasecond.prefer_top_level_constant", { name: "GIGASECOND_IN_MS", value: "(10 ** 9) * 1000" }]
    assert_equal [top_level], analyse("export const gigasecond = (date) => new Date(date.getTime() + (10 ** 9) * 1000);")
    assert_equal ["actionable"], types("export const gigasecond = (date) => new Date(date.getTime() + Math.pow(10, 12));")
  end

  def test_a_constant_in_the_function
    extracted = ["javascript.gigasecond.prefer_extracted_top_level_constant", { name: "GIGA_SECOND", value: "1000 * Math.pow(10, 9)" }]
    assert_equal [extracted], analyse("export function gigasecond(date) {\n  const GIGA_SECOND = 1000 * Math.pow(10, 9);\n" \
                                      "  return new Date(date.getTime() + GIGA_SECOND);\n}")
  end

  def test_an_export_list
    inline = ["javascript.gigasecond.export_inline", { "method.signature": "function gigasecond(entryDate) ..." }]
    assert_equal [inline], analyse("const GIGASECOND = 1e12;\nfunction gigasecond(entryDate) {\n" \
                                   "  return new Date(entryDate.getTime() + GIGASECOND);\n}\nexport { gigasecond };")
    arrow = "const GIGASECOND = 1e12;\nconst gigasecond = (date) => new Date(date.getTime() + GIGASECOND);\nexport { gigasecond };"
    assert_equal [["javascript.gigasecond.export_inline", { "method.signature": "const gigasecond = (date) => ..." }]], analyse(arrow)
    assert_equal ["informative"], types(arrow)
  end

  private
  def analyse(source) = comments("gigasecond", source)
  def types(source) = comment_types("gigasecond", source)
end
