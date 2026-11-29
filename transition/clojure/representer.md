# How Rosetta differs from the original Clojure representer

These are the Clojure-specific changes:

- **A macro defined by the solution is expanded where it is used**, if its parameters are plain names and its body is one syntax-quoted template. A `~rest` of its rest parameter becomes `(list ...)` of the arguments. The original representer never ran the solution's code, so it left these calls as written. For example, `` (defmacro m [a] `(inc ~a)) `` followed by `(m x)`, and the same macro followed by `(inc x)`, used to get different representations, and now generate the same representation.
- **`for` becomes calls to `map`, `mapcat`, `filter` and `take-while`**, which give the same sequence. The original representer printed the lazy-sequence code produced by expanding `for`. For example, `(for [x xs] (inc x))` and `(map (fn [x] (inc x)) xs)` now generate the same representation.
- **`ns` stays as one form**, with its name and every clause other than `:require`, `:use` and `:import`, and without its docstring and attribute map. The original representer printed the code produced by expanding `ns`, which sets the docstring. For example, `(ns app "Doc.")` and `(ns app)` now generate the same representation.
- **A top-level `comment` form no longer matters.** The original representer printed the `nil` that it expands to. For example, `(defn f [x] x)` followed by `(comment (f 1))`, and `(defn f [x] x)` on its own, now generate the same representation.
- **The order of a map's entries no longer matters if they are all strings, characters, numbers or keywords.** The original representer kept the order of a map with up to eight entries. For example, `(def m {:b 1 :a 2})` and `(def m {:a 2 :b 1})` now generate the same representation.
- **Every Clojure file the student submits counts.** The original representer only read `src/<exercise>.clj`. For example, a solution with `two_fer.clj` and an extra `helpers.clj`, and a solution with the same `two_fer.clj` and no `helpers.clj`, used to generate the same representation. Now they're different. The extra file can hold code that the solution uses, so a mentor might comment on it.
- **Rosetta expands a fixed list of core macros, and keeps every other macro as written.** The list is `->`, `->>`, `as->`, `cond->`, `cond->>`, `some->`, `some->>`, `when`, `when-not`, `if-not`, `cond`, `and`, `or`, `if-let`, `when-let`, `for`, `fn`, `defn`, `defn-`, `defmacro`, and `let` when it destructures. Every other form stays as written, such as `doseq`, `case`, `condp` and a `loop` that destructures. The original representer expanded every macro. For example, `(doseq [x xs] (println x))` used to be represented by the loop code produced by expanding `doseq`, and now stays as `doseq`. Rosetta never runs a macro, so it expands only the ones it knows, and [suggestions.md](./suggestions.md) proposes expanding more.
- **A `{:pre ...}` condition map and an `assert` in the body are now different.** The original representer expanded `defn`, which turns the map into an `assert`. For example, `(defn f [x] {:pre [(pos? x)]} x)` and `(defn f [x] (assert (pos? x)) x)` used to generate the same representation. Now they're different. Rosetta never runs Clojure's own expansion of `defn`, so it keeps the condition map as written.
- **A call through a namespace alias keeps the alias and the function's name.** The original representer replaced both with a placeholder. For example, `(str/upper-case x)` and `(str/lower-case x)` used to generate the same representation, and now they're different. `(str/upper-case x)` and `(s/upper-case x)`, with `clojure.string` loaded as `s`, are different as well. The two calls do different things, so the old representer merged them by accident.
- **Strings, ratios and numbers with a radix or suffix stay as written.** A string keeps its escapes as written, and a ratio, a number with a radix and a number with a suffix keep their text. The original representer printed the values given by the reader. For example, `"a\nb"` and a string with a real line break used to generate the same representation, and now they're different. The same goes for `2/4` and `1/2`, `2r101` and `5`, and `1N` and `1`. Rosetta keeps the text as written so that two different values never generate the same representation by mistake, and [suggestions.md](./suggestions.md) proposes reading these values.
- **A set keeps its written order unless its items are all strings, characters, numbers or keywords.** The original representer printed every set in the order of its items' hashes. For example, `(defn f [a b] #{a b})` and `(defn f [a b] #{b a})` used to generate the same representation. Now they're different. For now, Rosetta sorts only the sets of plain values, and [suggestions.md](./suggestions.md) proposes sorting every set.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style, number syntax and grouping brackets.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

## Syntactic sugar that generates the same representation

Clojure's reader reads each of these pairs as the same forms, and Clojure expands the macros in them to the same code, so Rosetta gives them one representation.
The old representer did the same, apart from the top-level `comment` form, the map order and the docstring of `ns` above.

- A reader macro and the form it stands for: `@x` → `(deref x)`, `'x` → `(quote x)` and `#'x` → `(var x)`.
- An anonymous function and `fn`: `#(inc %)` → `(fn [z] (inc z))`, and `%` → `%1`.
- `defn` and a `def` of a function: `(defn f [x] x)` → `(def f (fn [x] x))`, and `defn-` → `defn`.
- A top-level `comment` form and no form: `(comment (f 1))` → nothing.
- A core macro and the code it expands to: `(-> x inc (+ y))` → `(+ (inc x) y)`, `(->> x (map inc))` → `(map inc x)`, `(when x y)` → `(if x (do y))`, `(if-not x y)` → `(if (not x) y nil)` and `(cond x 1 :else 2)` → `(if x 1 (if :else 2 nil))`.
- Commas: `[1, 2]` → `[1 2]`.
- The order of a set's items and a map's entries, if they are all strings, characters, numbers or keywords: `#{2 1}` → `#{1 2}`, and `{:b 1 :a 2}` → `{:a 2 :b 1}`.
- Number syntax: `0x1F` → `31`, `017` → `15`, `0.90` → `0.9` and `1e3` → `1000.0`.
- Metadata and docstrings: `(defn ^:private f [^long x] x)` → `(defn f [x] x)`, `(defn f "Adds." [x] x)` → `(defn f [x] x)`, and `(ns app "Doc.")` → `(ns app)`.
