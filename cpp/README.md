# C++ project template

A C++23 template using CMake, Ninja and Clang. It has strict warnings,
clang-tidy, GoogleTest unit tests, sanitizers and coverage already set up.

The calculator in `src/`, `include/mock/` and `tests/` is mock code that shows
the build works. Replace it with your own.

## Requirements

- CMake 3.27+
- Ninja
- Clang with C++23 support, including its sanitizer and coverage runtimes
- clang-tidy (for Debug builds)

GoogleTest is downloaded automatically if it isn't installed.

## Build and run

```sh
cmake --preset debug
cmake --build --preset debug
./bin/x86_64/linux/Debug/Project
```

Binaries go to `bin/<arch>/<os>/<config>`, so the path depends on your system.
The test presets add a suffix, for example `Debug-tests` or `Debug-coverage`.

## Presets

| Preset     | Build type | Purpose                                  |
| ---------- | ---------- | ---------------------------------------- |
| `debug`    | Debug      | Everyday development                     |
| `release`  | Release    | Optimized build, without clang-tidy      |
| `tests`    | Debug      | Unit tests                               |
| `asan`     | Debug      | Unit tests with ASan and UBSan           |
| `tsan`     | Debug      | Unit tests with TSan, to find data races |
| `coverage` | Debug      | Unit tests with coverage data            |

The `asan` preset enables both ASan and UBSan. TSan has its own preset because it
can't be combined with ASan.

## Test

Use `tests`, `asan`, `tsan` or `coverage` as the preset:

```sh
cmake --preset tests
cmake --build --preset tests
ctest --preset tests
```

With `coverage`, running the tests writes `.gcda` files to `build/coverage`.
To turn them into a report, install [gcovr](https://gcovr.com) and run:

```sh
gcovr --gcov-executable "llvm-cov gcov" --filter src/ build/coverage
```

## Layout

```
CMakeLists.txt       Options and targets
CMakePresets.json    Build configurations
cmake/
  CheckTools.cmake         Checks for Ninja, Clang, clang-tidy and runtimes
  OutputDirectories.cmake  Where binaries are written
  ProjectOptions.cmake     Warnings, clang-tidy, sanitizers and coverage
  ThirdParty.cmake         Links the libraries in thirdparty/
include/             Headers
src/                 Sources; main.cpp is the application entry point
tests/               Unit tests
thirdparty/          Script that builds third-party libraries
```

New `.cpp` files in `src/` and `tests/` are picked up automatically. Everything
in `src/` except `main.cpp` is built into `ProjectLib`, which both the
application and the tests link to. It needs at least one source file.

## Using the template

1. Rename `Project` and `ProjectLib` in `CMakeLists.txt` and
   `tests/CMakeLists.txt`.
2. Rename `.gitignore_test` to `.gitignore`.
3. If you need third-party libraries, add their build steps to
   `thirdparty/build_dependencies.py` and run it.
