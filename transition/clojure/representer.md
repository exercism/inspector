Rosetta replaces `exercism/clojure-representer` for Clojure.
[The README](../README.md#representer) lists the differences that apply to every language.

- Rosetta expands a fixed list of core macros, and keeps every other macro as written.
- Rosetta expands a macro defined by the solution, which the old representer left as written.
- A `{:pre ...}` map no longer shares a representation with an `assert`.
- Library calls through an alias, such as `str/upper-case`, keep their names.
- Strings, ratios and numbers with a radix or suffix keep their spelling.
- A map's written order makes no difference, and a set of names keeps its written order.

## Solutions that now share a representation

- A macro defined by the solution is expanded where it is used, if its parameters are plain names and its body is one syntax-quoted template. A `~rest` of its rest parameter becomes `(list ...)` of the arguments. The old representer never ran the solution's code, so it left these calls as written.
  `` (defmacro m [a] `(inc ~a)) `` followed by `(m x)`, and the same macro followed by `(inc x)`, were two representations. Now they're one.
- `for` becomes calls to `map`, `mapcat`, `filter` and `take-while`, which give the same sequence. The old representer printed the lazy-sequence code that `for` expands to.
  `(for [x xs] (inc x))` and `(map (fn [x] (inc x)) xs)` were two representations. Now they're one.
- `ns` stays as one form, with its name and every clause other than `:require`, `:use` and `:import`, and without its docstring and attribute map. The old representer printed the code that `ns` expands to, which sets the docstring.
  `(ns app "Doc.")` and `(ns app)` were two representations. Now they're one.
- A top-level `comment` form makes no difference. The old representer printed the `nil` that it expands to.
  `(defn f [x] x)` followed by `(comment (f 1))`, and `(defn f [x] x)` on its own, were two representations. Now they're one.
- The order of a map's entries makes no difference if they are all strings, characters, numbers or keywords. The old representer kept the order of a map with up to eight entries.
  `(def m {:b 1 :a 2})` and `(def m {:a 2 :b 1})` were two representations. Now they're one.

## Solutions that no longer share a representation

- Rosetta reads every Clojure file that the student submitted. The old representer only read `src/<exercise>.clj`.
  A solution with `two_fer.clj` and an extra `helpers.clj`, and a solution with the same `two_fer.clj` and no `helpers.clj`, were one representation. Now they're two.
- Rosetta expands only these macros: `->`, `->>`, `as->`, `cond->`, `cond->>`, `some->`, `some->>`, `when`, `when-not`, `if-not`, `cond`, `and`, `or`, `if-let`, `when-let`, `for`, `fn`, `defn`, `defn-`, `defmacro`, and `let` when it destructures. Every other form stays as written, such as `doseq`, `case`, `condp` and a `loop` that destructures. The old representer expanded every macro.
  `(doseq [x xs] (println x))` was represented by the loop code that `doseq` expands to. Now it stays as `doseq`.
- A `{:pre ...}` condition map stays apart from an `assert` in the body. The old representer expanded `defn`, which turns the map into an `assert`.
  `(defn f [x] {:pre [(pos? x)]} x)` and `(defn f [x] (assert (pos? x)) x)` were one representation. Now they're two.
- A call through a namespace alias keeps the alias and the function's name. The old representer replaced both with a placeholder.
  `(str/upper-case x)` and `(str/lower-case x)` were one representation. Now they're two. `(str/upper-case x)` and `(s/upper-case x)`, with `clojure.string` loaded as `s`, are two as well.
- A string keeps its escapes as written. A ratio, a number with a radix and a number with a suffix keep their text. The old representer printed the values given by the reader.
  `"a\nb"` and a string with a real line break were one representation. Now they're two. So were `2/4` and `1/2`, `2r101` and `5`, and `1N` and `1`.
- A set keeps its written order unless its items are all strings, characters, numbers or keywords. The old representer printed every set in the order of its items' hashes.
  `(defn f [a b] #{a b})` and `(defn f [a b] #{b a})` were one representation. Now they're two.

## Spellings that share a representation

Clojure's reader reads each of these pairs as the same forms, and Clojure expands the macros in them to the same code, so Rosetta gives them one representation.
The old representer did the same, apart from the top-level `comment` form, the map order and the docstring of `ns` above.

- A reader macro and the form it stands for: `@x` → `(deref x)`, `'x` → `(quote x)` and `#'x` → `(var x)`.
- An anonymous function and `fn`: `#(inc %)` → `(fn [z] (inc z))`, and `%` → `%1`.
- `defn` and a `def` of a function: `(defn f [x] x)` → `(def f (fn [x] x))`, and `defn-` → `defn`.
- A top-level `comment` form and no form: `(comment (f 1))` → nothing.
- A core macro and the code it expands to: `(-> x inc (+ y))` → `(+ (inc x) y)`, `(->> x (map inc))` → `(map inc x)`, `(when x y)` → `(if x (do y))`, `(if-not x y)` → `(if (not x) y nil)` and `(cond x 1 :else 2)` → `(if x 1 (if :else 2 nil))`.
- Commas: `[1, 2]` → `[1 2]`.
- The order of a set's items and a map's entries, if they are all strings, characters, numbers or keywords: `#{2 1}` → `#{1 2}`, and `{:b 1 :a 2}` → `{:a 2 :b 1}`.
- Number spelling: `0x1F` → `31`, `017` → `15`, `0.90` → `0.9` and `1e3` → `1000.0`.
- Metadata and docstrings: `(defn ^:private f [^long x] x)` → `(defn f [x] x)`, `(defn f "Adds." [x] x)` → `(defn f [x] x)`, and `(ns app "Doc.")` → `(ns app)`.
