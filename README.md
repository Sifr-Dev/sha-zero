<div align="center">

<img src="assets/banner.svg" alt="sha-zero — SHA-256 from the specification" width="100%">

# sha-zero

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

SHA-256 in C++17, written from the FIPS 180-4 spec, with no crypto library. Use
it as a small library or as a command that hashes files and stdin.

<p align="center"><a href="README.ar.md">العربية</a> · <strong>English</strong></p>

## Install

No package yet. Build from source with CMake and a C++17 compiler:

```sh
git clone https://github.com/Sifr-Dev/sha-zero.git
cd sha-zero
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
```

The command is `./build/sifr-crypt` and the library target is `sifr::sha256`. To
install it for other projects:

```sh
cmake --install build --prefix /usr/local
```

CMake then finds it with `find_package(sifr-crypt CONFIG REQUIRED)` and links
`sifr::sha256`. `tests/package-check.sh` builds a small consumer that way, so
the package is checked on every run.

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

It prints the lowercase hex digest and nothing else. `-` or no argument reads
stdin. Open, read and output errors print a message and return 1, so a full disk
is reported instead of looking like success:

```console
$ ./build/sifr-crypt sha256 missing.txt
sifr-crypt: cannot open missing.txt: No such file or directory
$ echo $?
1
```

As a library:

```cpp
#include <sifr/sha256.h>

sifr::Sha256 hash;
hash.update(data, size);             // call as many times as you like
std::string hex = hash.hexdigest();  // const and repeatable, and you
                                     // can keep updating afterwards
```

## Performance

Scalar code with no CPU SHA extensions: about 328 MiB/s on a 512 MiB file,
against about 1,707 MiB/s for GNU `sha256sum` with SHA-NI on this machine. The
digests are identical. Method and hardware are in
[docs/benchmarks.md](docs/benchmarks.md).

## Limits

- SHA-256 only. No SHA-224, SHA-512, HMAC or key derivation. For passwords use
  Argon2, not this.
- No SHA-NI, ARMv8 crypto extensions or SIMD, so it is about five times slower
  than an accelerated hash on this CPU.
- Not audited for constant-time behaviour. It is a hash, not a MAC or a
  signature scheme.
- Inputs must be shorter than 2^64 bits, the FIPS 180-4 limit.
- Despite the repository name, there is no zero-knowledge code here.

## What it does not do

- No SHA-224 or SHA-512 variants.
- No HMAC-SHA-256 or HKDF on top of the compression core.
- No hardware-accelerated path.
- No streaming CLI mode and no multiple input files.
- No commitment, proof or other zero-knowledge primitive.

## Testing

```sh
cmake -S . -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build --parallel
ctest --test-dir build --output-on-failure
```

```console
$ ctest --test-dir build --output-on-failure
2/3 Test #2: differential .....................   Passed    1.22 sec
3/3 Test #3: cli ..............................   Passed    0.10 sec

100% tests passed out of 3
```

Three suites: FIPS vectors including one million `a` bytes and every padding
boundary, 372 cases compared with Python `hashlib` through stdin and a real
file, and the CLI failure paths. CI runs them with GCC release, GCC debug under
ASan and UBSan, and Clang release. The record is in
[docs/verification.md](docs/verification.md).

## License

MIT, see [LICENSE](LICENSE).

---

<p align="center">
  <img src="assets/negative-mark.svg" alt="Negative mark" width="40" height="40"><br>
  <a href="README.ar.md">العربية</a>
</p>
