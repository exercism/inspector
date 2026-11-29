require_relative "stage_helper"

class TypeScriptTwoFerAnalysisTest < Minitest::Test
  include TypeScriptAnalysis

  def test_the_exemplar_gets_no_comment
    assert_empty analyse("export function twoFer(name = 'you'): string {\n  return `One for ${name}, one for me.`;\n}")
  end

  def test_the_old_class_form
    assert_equal [["typescript.two-fer.optimise_default_value", { parameter: "name" }]],
      analyse("export class TwoFer {\n  static twoFer(name?: string): string {\n" \
              "    return `One for ${name ? name : 'you'}, one for me.`;\n  }\n}")
  end

  def test_string_concatenation
    assert_equal ["typescript.general.prefer_templated_strings"],
      analyse("export const twoFer = (name = 'you'): string => 'One for ' + name + ', one for me.';")
  end

  def test_loose_equality
    assert_includes analyse("export function twoFer(name?: string): string {\n  if (name == undefined) name = 'you';\n" \
                            "  return `One for ${name}, one for me.`;\n}"),
      "typescript.general.prefer_strict_equality"
  end

  def test_an_export_list
    assert_equal ["typescript.two-fer.export_inline"],
      analyse("const twoFer = (name = 'you'): string => `One for ${name}, one for me.`;\nexport { twoFer };")
  end

  def test_a_rest_parameter
    splat = ["typescript.general.unexpected_splat_args", { "splat-arg.name": "names", "parameter.type": "string" }]
    assert_equal [splat], analyse("export function twoFer(...names: string[]): string {\n" \
                                  "  return `One for ${names[0] ?? 'you'}, one for me.`;\n}")
  end

  def test_a_boxed_type
    boxed = ["typescript.general.unexpected_boxed_type", { "boxed.type": "String", "literal.type": "string" }]
    source = "export function twoFer(name: String = 'you'): string {\n  return `One for ${name}, one for me.`;\n}"
    assert_equal [boxed], analyse(source)
    assert_equal ["essential"], types(source)
    assert_empty analyse("type Name = string;\nexport function twoFer(name: Name = 'you'): string {\n" \
                         "  return `One for ${name}, one for me.`;\n}")
  end

  def test_relying_on_a_falsy_parameter
    falsy = ["typescript.two-fer.optimise_explicitly_default_value", { parameter: "name", maybe_undefined_expression: "name" }]
    assert_equal [falsy], analyse("export const twoFer = (name?: string): string => `One for ${name || 'you'}, one for me.`;")
  end

  def test_a_conditional_on_the_parameter
    assert_equal [["typescript.two-fer.optimise_default_value", { parameter: "name" }]],
      analyse("export function twoFer(name?: string): string {\n  if (!name) {\n    name = 'you';\n  }\n" \
              "  return `One for ${name}, one for me.`;\n}")
  end

  def test_no_return_type
    return_type = ["typescript.general.prefer_explicit_return_type", { signature: "const twoFer = (name = 'you')" }]
    source = "export const twoFer = (name = 'you') => `One for ${name}, one for me.`;"
    assert_equal [return_type], analyse(source)
    assert_equal ["actionable"], types(source)
    assert_equal [["typescript.general.prefer_explicit_return_type", { signature: "static twoFer(name: string = \"you\")" }]],
      analyse("export class TwoFer {\n  static twoFer(name: string = \"you\") {\n    return `One for ${name}, one for me.`;\n  }\n}")
  end

  private
  def analyse(source) = comments("two-fer", source)
  def types(source) = comment_types("two-fer", source)
end
