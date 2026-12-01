# Verification

## What the three suites cover

`ctest` runs three entries, and each one has a job of its own in the workflow.

- `unit` runs `tests/sha256_test.cpp`. It covers the FIPS 180-4 one-shot and
  streaming vectors (empty, `abc`, the 448-bit and 896-bit multi-block messages,
  and one million `a` bytes), every split of those messages, byte-at-a-time
  hashes for sizes 0 to 257, every split of a 1025-byte deterministic binary
  message, and explicit NUL, `0x80` and `0xff` bytes. It also checks that
  `finish()` and `hexdigest()` are const and repeatable, that updates may
  continue after them, that copies hash independently, and that an empty null
  buffer is accepted while a nonempty null one is not.
- `differential` runs `tests/differential.py` against the built binary: 372
  deterministic cases through both stdin and a real file, compared with Python
  `hashlib`. The cases cover lengths 0 to 257, block and read-buffer boundaries,
  100 randomized lengths, one million bytes, and 8 MiB + 137 bytes.
- `cli` runs `tests/cli_test.py`: implicit and explicit stdin, binary files,
  filenames with spaces, large I/O, an invalid command, invalid arity and
  options, a missing file, a directory, a read failure, a write-only stdin
  descriptor, and a `/dev/full` output failure.

## Local results

GCC 16.2.1, Clang 23.1.5, CMake 4.5.0, Python 3.14.10, on x86-64 Linux. Every
configuration below is built with `-DSIFR_WARNINGS_AS_ERRORS=ON` and then run
with `ctest --output-on-failure`.

| Configuration | Result | CTest time |
|---|---|---|
| GCC 16.2.1, Release | 3/3 passed | 1.4 s |
| Clang 23.1.5, Release | 3/3 passed | 1.4 s |
| GCC 16.2.1, Debug, ASan + UBSan, leak detection, UBSan halt-on-error | 3/3 passed | 10.7 s |

```console
$ cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
$ cmake --build build --parallel
$ ctest --test-dir build --output-on-failure
2/3 Test #2: differential .....................   Passed    1.22 sec
3/3 Test #3: cli ..............................   Passed    0.10 sec

100% tests passed out of 3
```

No sanitizer diagnostics occurred.

## Sanitizer configuration

```sh
cmake -S . -B build-sanitized -DCMAKE_BUILD_TYPE=Debug -DSIFR_ENABLE_SANITIZERS=ON
cmake --build build-sanitized
ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 \
  ctest --test-dir build-sanitized --output-on-failure
```

## Packaging

`cmake --install` writes the CLI, the static library, the public header, the
exported target `sifr::sha256` and the CMake config files for
`find_package(sifr-crypt CONFIG REQUIRED)`. The `package` job installs into a
staging prefix, builds a small consumer project against it, and runs the
installed binary's `--version`. `tests/package-check.sh` does the same locally.

## CLI failures

```console
$ ./build/sifr-crypt sha256 missing.txt
sifr-crypt: cannot open missing.txt: No such file or directory
$ echo $?
1

$ printf 'abc' | ./build/sifr-crypt sha256 > /dev/full
sifr-crypt: cannot write digest
$ echo $?
1
```

## CI

`.github/workflows/ci.yml` runs `gcc-release`, `gcc-debug-sanitized` and
`clang-release` on every push and pull request, then the `package` job. Builds
treat warnings as errors.
