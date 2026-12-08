# Limits

**English** | [العربية](ar/limits.md)

sha-zero implements SHA-256 and nothing above it. The boundary is deliberate:
the code is small because it solves one problem, and the gaps below are the price
of that size.

## One algorithm

There is no SHA-224. SHA-224 is SHA-256 with a different initial state and a
truncated output, and this library does not expose it. There is no SHA-512 or
SHA-384, which need 64-bit words and a different schedule. There is no SHA-3.

The name of the repository does not describe the algorithm. sha-zero is the
project name; there is no zero-knowledge construction, commitment, proof or
signature in the tree.

## No message authentication or key derivation

HMAC-SHA-256, HKDF, PBKDF2 and Argon2 are absent. A bare hash is not a MAC: an
attacker who can choose the message can compute the same digest. Use a library
that implements HMAC when a key is involved, and use Argon2 or scrypt for
password storage. This code does not try to be those things.

## No hardware acceleration

The implementation is portable scalar C++17. It does not use the x86 SHA
extensions, the ARMv8 cryptography extensions, or SIMD. On a CPU with SHA-NI,
GNU `sha256sum` is about five times faster:

| Tool | 512 MiB, best of three | Throughput |
|---|---|---|
| `sifr-crypt` | 1.53 s | about 335 MiB/s |
| `sha256sum` (coreutils 9.12) | 0.28 s | about 1830 MiB/s |

The digests are identical. The difference is the missing instruction, not a
difference in what is computed. Details and the machine are in
[benchmarks.md](benchmarks.md).

## Not constant-time

The compression function uses ordinary integer arithmetic and table-free
constants, so it has no data-dependent branches or memory accesses. That is a
useful property, but this code has not been reviewed or measured for
constant-time behaviour, and it makes no such guarantee. SHA-256 is a hash, not
a MAC or a signature scheme, and side channels are not the threat it addresses.

No third-party audit has been performed. The test vectors and the differential
tests show that the output matches the standard; they are not a security review.

## Input size

FIPS 180-4 caps a message at 2^64 - 1 bits. The library counts bytes in a
64-bit counter and throws `std::length_error` before the count can exceed
`UINT64_MAX / 8`. A caller that needs to hash more than that must split the
input and combine the results with a construction of its own, which is no longer
plain SHA-256.

The CLI has no size limit beyond that. It reads until end of file.

## Command line scope

The command handles exactly one input per invocation:

- It cannot hash several files in one call.
- It does not read a list of digests, and it has no `-c` check mode.
- It prints the digest alone, not the `<digest>  <name>` format that
  `sha256sum` produces, so its output is not a drop-in replacement in scripts
  that parse that format.
- It has no recursive or tree hashing mode.
- It does not follow a special convention for `-` other than reading standard
  input, and it does not accept `--` as an end-of-options marker.
- It writes one digest to standard output and diagnostics to standard error.
  Exit status is 0 on success, 1 on an I/O error, and 2 on a usage error.

## Platform and build

The build requires CMake 3.16 or newer and a C++17 compiler. The library itself
has no dependency beyond the C++ standard library. The CLI uses C stdio and
works on POSIX systems; the failure-path tests that rely on `/dev/full` and
directory read errors are Linux specific.

## Not a validated module

The algorithm follows FIPS 180-4 and matches its published vectors. That is not
the same as FIPS 140-3 validation, and no certificate is claimed. A deployment
that requires a validated cryptographic module needs a different product.
