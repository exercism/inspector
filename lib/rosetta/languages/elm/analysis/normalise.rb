# docs/writing-generate-ast.md defines the helpers in this file.
# This stage runs only on the analysis's tree. A student can import a
# module's functions under another name, or expose them so they need no
# module name, and the tests can't tell. So this stage writes each call
# to an imported function with the module's own name, and each check can
# then find it with one pattern, such as `Set.diff`.
module Rosetta::Languages::Elm::Analysis
  class Normalise < Rosetta::Engine::Normalise
    def call
      super.tap do |root|
        write_each_imported_function_with_its_module_name!(root)
        write_basics_functions_without_their_module_name!(root)
      end
    end

    private
    # Write a function from an aliased module, or a function that an import
    # exposes, with the module's name. Keep the imports as they are.
    # import Set as S  ->  S.diff a b  ->  Set.diff a b
    # import Set exposing (diff)  ->  diff a b  ->  Set.diff a b
    def write_each_imported_function_with_its_module_name!(root)
      imports = root.children.select { |node| node.type == "import_clause" }
      aliases = imports.to_h { |import| [import[:asClause]&.[](:name)&.text, import[:moduleName]] }.except(nil)
      exposed = imports.flat_map { |import| exposed_values(import).map { |name| [name, import[:moduleName]] } }.to_h

      each_node(root) do |node, _|
        next unless node.type == "value_qid"

        module_name = node.children.one? ? exposed[node.children.first.text] : aliases[node.children.first.text]
        node.children = [*qualifier(module_name), *node.children.last(1)] if module_name
      end
    end

    # Write a function from Basics, which every module imports, with no
    # module name.
    # Basics.max a b  ->  max a b
    def write_basics_functions_without_their_module_name!(root)
      each_node(root) do |node, _|
        if node.type == "value_qid" && node.children.size == 3 && node.children.first.text == "Basics"
          node.children = node.children.last(1)
        end
      end
    end

    def exposed_values(import)
      values = Array(import[:exposing]&.children).select { |item| item.type == "exposed_value" }
      values.map { |value| value.children.first.text }
    end

    # The module's name and a dot, to put in front of a function's name.
    # List.Extra  ->  List . Extra .
    def qualifier(module_name)
      module_name.children.flat_map do |part|
        part.type == "upper_case_identifier" ? [leaf(:upper_case_identifier, part.text)] : [copy(part)]
      end + [build(:dot, token("."))]
    end
  end
end
