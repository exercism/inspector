# How Rosetta differs from the original C++ representer

These are the C++-specific changes:

- **Operator words and their symbols are the same.** For example, `return a and not b;` and `return a && !b;` used to get different representations, and now generate the same representation. Each word is syntactic sugar for the same operator.
- **`class` and `typename` in a template parameter are the same.** For example, `template <class T>` and `template <typename T>` now generate the same representation. C++ reads both the same in a template parameter.
- **Braces around the body of an `if`, `else` or loop no longer matter if the body is a single statement**, and `else if` is the same as `else { if ... }`. For example, `if (a) return 1;` and `if (a) { return 1; }` now generate the same representation. The compiler runs the same code either way.
- **Each string is written as its value, and strings written next to each other are joined.** For example, `return "a" "b";` and `return "ab";` now generate the same representation, and so do `R"(a\n)"` and `"a\\n"`. The compiler reads both as the same string.
- **Each integer that fits in an int, and each decimal without a suffix, is written as its value.** For example, `return 1'000;`, `return 0x3E8;` and `return 1000;` used to get three representations, and now generate the same representation. The compiler reads them all as the same value.
- **`using namespace std;` and `using std::string;` outside a class no longer matter**, because they only make names available. A `using` in a class, such as `using B::B;`, stays. For example, `using namespace std;` followed by `string f()`, and `string f()` on its own, now generate the same representation.
- **Library functions and methods keep their names.** The original representer replaced every name with a placeholder, apart from the name after `std::`. For example, `return s.size();` and `return s.length();` used to generate the same representation. Now they're different. The old representer merged calls to different library functions by accident, such as `s.empty()` and `s.clear()`.
- **`#define`s, and every `#if`, `#ifdef` and `#ifndef` other than an include guard, now make a difference**, because they change the code. The original representer dropped every preprocessor line. For example, `#define N 3` followed by `return N;`, and `return 3;`, used to generate the same representation. Now they're different.
- **An include guard written as `#if !defined(LEAP_H)` stays**, so it no longer generates the same representation as `#ifndef LEAP_H` or `#pragma once`. For example, a header wrapped in `#if !defined(TWO_FER_H)` and the same header wrapped in `#ifndef TWO_FER_H` used to generate the same representation. Now they're different. Rosetta reads only the `#ifndef` form as an include guard, so this `#if` makes a difference like every other `#if`.

## Global changes

Additionally, there are several global changes that apply (see the [transition README](../README.md#representer) for full details):

- We strip comments and imports.
- We normalise names, quote style and number syntax.
- The names and order of files don't matter.
- A solution that doesn't parse gets a representation from Basic.

One of the README's global changes doesn't apply to C++:

- **Brackets that only group still make a difference**, as they did before. For example, `return (a * b) + 1;` and `return a * b + 1;` get different representations.

## Syntactic sugar that generates the same representation

The C++ compiler reads each of these pairs as the same program, so Rosetta gives them one representation.

- How an integer is written, if it fits in an int and has no suffix: `0x1F` → `31`, `017` → `15`, `0b101` → `5` and `1'000` → `1000`.
- How a decimal without a suffix is written: `1.50` → `1.5`, and `1e3` → `1000.0`.
- An escape in a string and the character it stands for: `"a\x41"` → `"aA"`.
- A raw string and the same string with escapes: `R"(a\n)"` → `"a\\n"`.
- Strings written next to each other and the joined string: `"a" "b"` → `"ab"`.
- Operator words and their symbols: `a and not b` → `a && !b`, `a or b` → `a || b`, `a not_eq b` → `a != b`, `a xor b` → `a ^ b` and `a or_eq b` → `a |= b`.
- `class` and `typename` in a template parameter: `template <class T>` → `template <typename T>`.
- Braces around a single statement: `if (a) return 1;` → `if (a) { return 1; }`, and the same for `else`, `while`, `for`, a range `for` and `do`. `else if` is the same as `else { if ... }`.
- An include guard around the whole file and `#pragma once`: `#ifndef LEAP_H`, `#define LEAP_H` ... `#endif` → `#pragma once`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum e { A, B, }` → `enum e { A, B }`.
