# Verification

**English** | [العربية](ar/verification.md)

The implementation is checked against published SHA-256 vectors, against an
independent implementation on random and structured input, and through the
command line as a user would call it. `ctest` runs the first two groups as the
`unit` and `differential` test entries and the third as `cli`. The `unit` entry
is always registered. `differential` and `cli` need a Python 3 interpreter and
are registered when CMake finds one.

## Published vectors

`tests/sha256_test.cpp` hard-codes the NIST example messages from FIPS 180-4 and
compares the full 256-bit digest:

| Message | Bytes | Expected digest |
|---|---|---|
| empty | 0 | `e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855` |
| `abc` | 3 | `ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad` |
| `abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq` | 56 | `248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1` |
| `abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmnoijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu` | 112 | `cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1` |
| one million `a` bytes | 1000000 | `cdc76e5c9914fb9281a1c7e284d73e67f1809a48a497200e046d39ccc7112cd0` |

The 56-byte and 112-byte messages cross the 448-bit and 896-bit boundaries, so
they exercise padding that needs one final block and padding that needs two.

Each vector is hashed twice. The one-shot path calls the static helper. The
streaming path splits the same bytes at every possible offset, from zero to the
full length, and hashes the two pieces with separate `update()` calls. A
streaming implementation that mishandles a partial buffer fails at some split.
The million-byte vector is also streamed in chunks of 1, 55, 56, 63, 64, 65,
4096 and 65536 bytes, which covers buffer sizes below, at, and above the block
size.

The test then hashes sizes 0 through 257 of a deterministic binary message one
byte at a time and compares each result with the one-shot digest of the same
bytes. It repeats every two-chunk split of a 1025-byte message, so a message
spanning seventeen blocks is checked at every internal boundary. A fixed input
containing `0x00`, `0x80` and `0xff` bytes pins the behaviour on data that is
not text.

## API contract checks

The same test file asserts the parts of the interface that are easy to break:

- `hexdigest(nullptr, 0)` returns the empty digest.
- `hash(nullptr, 1)` throws `std::invalid_argument`.
- `finish()` and `hexdigest()` are repeatable and do not consume state.
- An update after `finish()` continues from the previous state.
- A copy of a hash produces the same digest as the original.

## Differential testing

`tests/differential.py` compares the built binary with Python `hashlib.sha256`
on 372 deterministic cases. The seed is fixed, so a failure reproduces exactly.
The lengths are every value from 0 to 257, the block and I/O boundaries 511,
512, 513, 1023, 1024, 1025, 4095, 4096, 4097, 65535, 65536, 65537 and 1000000,
one hundred random lengths below 200000, and one 8 MiB plus 137 byte input whose
size is not a multiple of the CLI read buffer.

Every case goes through the binary twice: once with the data on standard input
and once through a real file. The test requires exit status 0, an empty standard
error, and exactly the `hashlib` digest followed by a newline on standard output.
Binary input, embedded NUL bytes and sizes that do not align with the 64 KiB
read buffer are therefore covered by an implementation that shares no code with
this one.

## Command line behaviour

`tests/cli_test.py` runs the binary as a black box:

- implicit standard input, explicit `-`, and a file containing empty, text,
  binary and multi-line data
- a file name with a space
- input larger than one read buffer, through both stdin and a file
- missing command, unknown command, too many arguments, and `--version` with an
  extra argument
- a missing file, a directory, and a write-only standard input
- `/dev/full` as standard output, which must report a write failure and return
  nonzero
- `--version`, which must print exactly `sifr-crypt 0.2.0`

The directory and `/dev/full` cases are Linux specific and are skipped on other
platforms.

## Reference run

Run on x86-64 Linux, kernel 7.3.6, AMD Ryzen 7 7435HS, GCC 16.2.1, CMake 4.5.1,
Python 3.14.10:

```console
$ cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
$ cmake --build build --parallel
$ ctest --test-dir build --output-on-failure
Test project <checkout>/build
    Start 1: unit
1/3 Test #1: unit .............................   Passed    0.04 sec
    Start 2: differential
2/3 Test #2: differential .....................   Passed    1.34 sec
    Start 3: cli
3/3 Test #3: cli ..............................   Passed    0.12 sec

100% tests passed out of 3

Total Test time (real) =   1.51 sec
```

The build treats warnings as errors, with `-Wall -Wextra -Wpedantic
-Wconversion -Wsign-conversion -Wshadow`.

## Sanitizers

Debug builds can run under AddressSanitizer and UndefinedBehaviorSanitizer:

```sh
cmake -S . -B build-sanitized -DCMAKE_BUILD_TYPE=Debug -DSIFR_ENABLE_SANITIZERS=ON
cmake --build build-sanitized --parallel
ASAN_OPTIONS=detect_leaks=1 UBSAN_OPTIONS=halt_on_error=1 \
  ctest --test-dir build-sanitized --output-on-failure
```

A reference run with GCC 16.2.1 reported:

```console
1/3 Test #1: unit .............................   Passed    0.67 sec
2/3 Test #2: differential .....................   Passed    9.75 sec
3/3 Test #3: cli ..............................   Passed    0.43 sec

100% tests passed out of 3

Total Test time (real) =  10.87 sec
```

No sanitizer diagnostic was written during the run.

## Installed package

`cmake --install build --prefix /tmp/sifr-crypt-prefix` writes the command, the
static library, the public header, the licence and the CMake package files:

```text
/tmp/sifr-crypt-prefix/bin/sifr-crypt
/tmp/sifr-crypt-prefix/include/sifr/sha256.h
/tmp/sifr-crypt-prefix/lib/libsifr_sha256.a
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-cryptConfig.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-cryptConfigVersion.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-crypt-targets.cmake
/tmp/sifr-crypt-prefix/lib/cmake/sifr-crypt/sifr-crypt-targets-release.cmake
/tmp/sifr-crypt-prefix/share/licenses/sifr-crypt/LICENSE
```

A separate consumer project with its own `CMakeLists.txt` and `main.cpp`:

```cmake
cmake_minimum_required(VERSION 3.16)
project(consumer LANGUAGES CXX)
find_package(sifr-crypt CONFIG REQUIRED)
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE sifr::sha256)
```

```cpp
#include <sifr/sha256.h>
#include <iostream>

int main()
{
    std::cout << sifr::Sha256::hexdigest("abc", 3) << '\n';
}
```

builds against the installed package and produces the expected digest:

```console
$ cmake -S /tmp/sifr-crypt-consumer -B /tmp/sifr-crypt-consumer/build -DCMAKE_PREFIX_PATH=/tmp/sifr-crypt-prefix
$ cmake --build /tmp/sifr-crypt-consumer/build
$ /tmp/sifr-crypt-consumer/build/consumer
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
```

The installed command reports its version and hashes the same input:

```console
$ /tmp/sifr-crypt-prefix/bin/sifr-crypt --version
sifr-crypt 0.2.0
```

`tests/package-check.sh` repeats this cycle in a temporary prefix and fails if
the consumer or the installed command does not run.

## Continuous integration

`.github/workflows/ci.yml` builds and tests three configurations on every push
and pull request:

| Job | Compiler | Build | Sanitizers |
|---|---|---|---|
| `gcc-release` | GCC | Release | off |
| `gcc-debug-sanitized` | GCC | Debug | ASan + UBSan, leak detection, halt on error |
| `clang-release` | Clang | Release | off |

A fourth job builds the release tree, checks the version string, installs into a
staging prefix, produces the release tarball, and runs `tests/package-check.sh`,
which builds a separate consumer project against the installed CMake package.
