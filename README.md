<div align="center">

# sha-zero

<p align="center"><img src="assets/brand/product.svg" alt="sha-zero" width="64" height="64"></p>

```text
 ████ █   █  ███        █████ █████ ████   ███
█     █   █ █   █          █  █     █   █ █   █
 ███  █████ █████  ███    █   ████  ████  █   █
    █ █   █ █   █        █    █     █  █  █   █
████  █   █ █   █       █████ █████ █   █  ███
```

**SHA-256 written from FIPS 180-4 in C++17, with no crypto dependencies.**

<p>
  <img alt="C++17" src="https://img.shields.io/badge/C%2B%2B-17-00599C?style=for-the-badge&logo=cplusplus&logoColor=white&labelColor=05070a">
  <img alt="Build: CMake" src="https://img.shields.io/badge/BUILD-CMAKE-c8cdd7?style=for-the-badge&labelColor=05070a">
  <img alt="CTest: 3 of 3" src="https://img.shields.io/badge/CTEST-3%2F3_PASSING-39c5cf?style=for-the-badge&labelColor=05070a">
  <img alt="License MIT" src="https://img.shields.io/badge/LICENSE-MIT-2ea043?style=for-the-badge&labelColor=05070a">
  <img alt="CI" src="https://github.com/Sifr-Dev/sha-zero/actions/workflows/ci.yml/badge.svg">
</p>

</div>

sha-zero is a SHA-256 implementation in C++17, written from FIPS 180-4, with no
OpenSSL and no platform crypto calls. It ships as a small library and as a
command that hashes a file or standard input. Use it when you need SHA-256 in a
C++ program without taking on a large dependency, or when you want to read the
whole implementation in one sitting.

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

## Build from source

The supported install is from source. A C++17 compiler and CMake 3.16 or newer
are enough. Three commands:

```sh
git clone https://github.com/Sifr-Dev/sha-zero.git
cd sha-zero && cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

The command is `./build/sifr-crypt`. The library target is `sifr::sha256`. The
0.2.0 source is tagged `v0.2.0`; build it with the commands above (no prebuilt
archive is published for this version). Changes between
releases are in the [changelog](CHANGELOG.md).

To install the command, the static library, the header and the CMake package:

```sh
cmake --install build --prefix /tmp/sifr-crypt-prefix
```

Replace the prefix with the location you want. CMake then finds the package
with `find_package(sifr-crypt CONFIG REQUIRED)` and links `sifr::sha256`.

## Run it

```console
$ printf 'abc' | ./build/sifr-crypt sha256
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad

$ printf 'abc' | sha256sum
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad  -

$ ./build/sifr-crypt sha256 LICENSE
573e169e90bc2855c1f4974a744bd7cbc9eb72841541a30c6224a7cbdde28ca4

$ ./build/sifr-crypt
usage: sifr-crypt sha256 [file|-]
```

It prints 64 lowercase hex characters and a newline, and nothing else. `-` or no
argument reads standard input. A missing file, a read error, a close error or a
failed write prints a message to standard error and returns 1, so a full disk is
reported instead of looking like success:

```console
$ ./build/sifr-crypt sha256 missing.txt
sifr-crypt: cannot open missing.txt: No such file or directory
$ echo $?
1
```

## Use it as a library

```cpp
#include <sifr/sha256.h>

sifr::Sha256 hash;
hash.update(data, size);             // call as many times as you like
std::string hex = hash.hexdigest();  // const and repeatable, and you
                                     // can keep updating afterwards
```

`update()` takes any contiguous buffer. `finish()` returns the 32 raw bytes and
`hexdigest()` returns the hexadecimal form. Both are `const`, both are
repeatable, and neither consumes the state. The class is copyable, and a copy
hashes independently. A one-shot static helper is available as
`sifr::Sha256::hexdigest(data, size)`.

A consumer project needs nothing beyond the package name and the target:

```cmake
find_package(sifr-crypt CONFIG REQUIRED)
add_executable(consumer main.cpp)
target_link_libraries(consumer PRIVATE sifr::sha256)
```

Configure it with `-DCMAKE_PREFIX_PATH=/tmp/sifr-crypt-prefix`. `tests/package-check.sh`
performs exactly this install-and-consume cycle, and CI runs it on every push.

## Performance and comparison with coreutils

SHA-256 over a 512 MiB file, best of three runs, on an AMD Ryzen 7 7435HS with
GCC 16.2.1:

| | sha-zero | GNU `sha256sum` 9.12 |
|---|---|---|
| Time | 1.53 s | 0.28 s |
| Effective throughput | about 335 MiB/s | about 1830 MiB/s |
| Peak RSS | 3.7 MB | 4.4 MB |
| Digest | identical | identical |

The gap is hardware acceleration. GNU `sha256sum` uses the CPU's SHA-NI
instructions; this implementation is portable scalar code with no SHA
extensions, no ARMv8 crypto extensions and no SIMD. The digest is the same
because both compute SHA-256. The 5.5 to 1 ratio is the cost of staying
portable. Method and hardware are in [docs/benchmarks.md](docs/benchmarks.md).

The commands also differ in shape. `sha256sum` accepts many files, prints
`<digest>  <name>`, and can verify a list with `-c`. `sifr-crypt` hashes one
input and prints the digest alone.

## Limits

- SHA-256 only. No SHA-224, SHA-512, SHA-3, HMAC or key derivation. For
  passwords use Argon2, not this.
- No hardware acceleration, so it is about five times slower than `sha256sum`
  on a CPU with SHA-NI.
- Not reviewed for constant-time behaviour. It is a hash, not a MAC or a
  signature scheme, and it is not a FIPS validated module.
- Inputs must be shorter than 2^64 bits, the FIPS 180-4 limit. The library
  throws `std::length_error` before the counter can overflow.
- One input per CLI invocation, no check mode, and no output compatible with
  `sha256sum` verification.
- Despite the repository name, there is no zero-knowledge code here.

The full list is in [docs/limits.md](docs/limits.md).

## What it does not do

- No SHA-224 or SHA-512 variants.
- No HMAC-SHA-256, HKDF, PBKDF2 or other construction on top of the compression
  function.
- No SHA-NI, ARMv8 crypto extensions or SIMD path.
- No streaming CLI mode, multiple input files or digest checking.
- No commitment, proof or other zero-knowledge primitive.

## Testing

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

```console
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

Three suites. `unit` checks the NIST example vectors including one million `a`
bytes, every split of each vector, byte-at-a-time hashing from 0 to 257 bytes,
every split of a multi-block message, binary data, and the API contract.
`differential` compares 372 cases with Python `hashlib` through both standard
input and a real file. `cli` covers input selection, large I/O, and the failure
paths. CI runs GCC release, GCC debug under AddressSanitizer and
UndefinedBehaviorSanitizer, and Clang release, all with warnings as errors. The
differential and CLI suites use Python 3 and are registered when CMake finds an
interpreter; the unit suite has no such dependency. The record and the exact
coverage are in [docs/verification.md](docs/verification.md).

## Documentation

- [Architecture](docs/architecture.md): the compression function, the message
  schedule, padding and the streaming API.
- [Verification](docs/verification.md): the vectors, the differential tests and
  the reference results.
- [Benchmarks](docs/benchmarks.md): the measurement and the comparison.
- [Limits](docs/limits.md): what the implementation deliberately leaves out.
- [Arabic editions](docs/ar/): the same deep documents in Arabic.

<p align="center"><picture><source media="(prefers-color-scheme: light)" srcset="assets/brand/lockup-horizontal-light.svg"><img src="assets/brand/lockup-horizontal-dark.svg" alt="Sifr" width="240"></picture><br><sub><a href="https://sifr.is-a.dev/p/sha-zero/">sha-zero</a> · part of <a href="https://sifr.is-a.dev">Sifr</a> · <a href="assets/brand/README.md">Brand assets</a></sub></p>

## License

MIT, copyright 2026 Mohamed Salahy. See [LICENSE](LICENSE).
