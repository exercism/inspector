Rosetta replaces `exercism/cpp-representer` for C++.
[The README](../README.md#representer) lists the differences that apply to every language.

- Library functions and methods keep their names, so `s.size()` and `s.length()` no longer share a representation.
- Operator words, `class` and `typename` in a template, and braces around a single statement make no difference.
- `using namespace std;` makes no difference.
- `#define`s, and include guards written with `#if !defined`, now make a difference.
- Brackets that only group still make a difference.

## Solutions that now share a representation

- Operator words share a representation with their symbols.
  `return a and not b;` and `return a && !b;` were two representations. Now they're one.
- `class` and `typename` in a template parameter make no difference.
  `template <class T>` and `template <typename T>` were two representations. Now they're one.
- Braces around the body of an `if`, `else` or loop make no difference when the body is a single statement, and `else if` shares a representation with `else { if ... }`.
  `if (a) return 1;` and `if (a) { return 1; }` were two representations. Now they're one.
- Each string is written as its value, and strings written next to each other are joined.
  `return "a" "b";` and `return "ab";` were two representations. Now they're one. So were `R"(a\n)"` and `"a\\n"`.
- Each integer that fits in an int, and each decimal without a suffix, is written as its value.
  `return 1'000;`, `return 0x3E8;` and `return 1000;` were three representations. Now they're one.
- `using namespace std;` and `using std::string;` outside a class make no difference, because they only make names available. A `using` in a class, such as `using B::B;`, stays.
  `using namespace std;` followed by `string f()`, and `string f()` on its own, were two representations. Now they're one.
## Solutions that no longer share a representation

- Library functions and methods keep their names. The old representer replaced every name with a placeholder, apart from the name after `std::`.
  `return s.size();` and `return s.length();` were one representation. Now they're two.
- `#define`s, and every `#if`, `#ifdef` and `#ifndef` other than an include guard, stay, because they change the code. The old representer dropped every preprocessor line.
  `#define N 3` followed by `return N;`, and `return 3;`, were one representation. Now they're two.
- An include guard written as `#if !defined(LEAP_H)` stays, so it no longer shares a representation with `#ifndef LEAP_H` or `#pragma once`.
  A header wrapped in `#if !defined(TWO_FER_H)` and the same header wrapped in `#ifndef TWO_FER_H` were one representation. Now they're two.
## Solutions that still get two representations

- Brackets that only group still make a difference, as they did before.
  `return (a * b) + 1;` and `return a * b + 1;` get two representations.

## Spellings that share a representation

The C++ compiler reads each of these pairs as the same program, so Rosetta gives them one representation.

- The spelling of an integer that fits in an int and has no suffix: `0x1F` → `31`, `017` → `15`, `0b101` → `5` and `1'000` → `1000`.
- The spelling of a decimal without a suffix: `1.50` → `1.5`, and `1e3` → `1000.0`.
- An escape in a string and the character it stands for: `"a\x41"` → `"aA"`.
- A raw string and its escaped spelling: `R"(a\n)"` → `"a\\n"`.
- Strings written next to each other and the joined string: `"a" "b"` → `"ab"`.
- Operator words and their symbols: `a and not b` → `a && !b`, `a or b` → `a || b`, `a not_eq b` → `a != b`, `a xor b` → `a ^ b` and `a or_eq b` → `a |= b`.
- `class` and `typename` in a template parameter: `template <class T>` → `template <typename T>`.
- Braces around a single statement: `if (a) return 1;` → `if (a) { return 1; }`, and the same for `else`, `while`, `for`, a range `for` and `do`. `else if` is the same as `else { if ... }`.
- An include guard around the whole file and `#pragma once`: `#ifndef LEAP_H`, `#define LEAP_H` ... `#endif` → `#pragma once`.
- A trailing comma after the last item: `{1, 2,}` → `{1, 2}`, and `enum e { A, B, }` → `enum e { A, B }`.
