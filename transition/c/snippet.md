Rosetta replaces `exercism/snippet-extractor` for C.
[The README](../README.md#snippet) lists the differences that apply to every language.

- The snippet skips an `#include` with no space after it.
- A header with an include guard keeps its `#ifndef` line.

## What the snippet leaves out

- The snippet skips an `#include` at the top of the file with no space before the file name. Snippet-extractor only skipped `#include` followed by a space.
  For this file, the snippet started at `#include<math.h>`. Now it starts at `int f(void)`:
  ```c
  #include<math.h>
  #include "x.h"

  int f(void) { return 1; }
  ```

## What the snippet keeps

- In a file with an include guard around all its code, the snippet keeps the `#ifndef` line. Snippet-extractor skipped it. The snippet comes from the `.c` file in C's exercises, so this rarely shows.
  For this file, the snippet started at `#define LEAP_H`. Now it starts at `#ifndef LEAP_H`:
  ```c
  #ifndef LEAP_H
  #define LEAP_H
  #include <stdbool.h>
  bool leap(int y);
  #endif
  ```
