# How Rosetta differs from the original snippet extractor for C

These are the C-specific changes:

- **The snippet skips an `#include` at the top of the file with no space before the file name.** The original snippet extractor only skipped `#include` followed by a space. For example, the snippet for this file used to start at `#include<math.h>`, and now starts at `int f(void)`:
  ```c
  #include<math.h>
  #include "x.h"

  int f(void) { return 1; }
  ```
- **The snippet keeps the `#ifndef` line in a file with an include guard around all its code.** The original snippet extractor skipped it. The snippet comes from the `.c` file in C's exercises, so this rarely shows. The `#define` makes little sense without its `#ifndef`, so the snippet now shows the guard as it was written. For example, the snippet for this file used to start at `#define LEAP_H`, and now starts at `#ifndef LEAP_H`:
  ```c
  #ifndef LEAP_H
  #define LEAP_H
  #include <stdbool.h>
  bool leap(int y);
  #endif
  ```

## Global changes

Additionally, there are global changes that apply (see the [transition README](../README.md#snippet) for full details):

- Every comment is removed, wherever it is.
- Tracks without their own rules lose their comments too.
