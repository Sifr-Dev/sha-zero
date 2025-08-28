# Verification evidence

This log records commands and results for `renaissance/sha256-verification` on 2025-01-06 (Africa/Cairo), on x86-64 Linux. No output is copied from the baseline README.

## Baseline inspection

- `origin/HEAD` and the default branch resolve to `origin/master` at `9876dd4af51d2bc11fa10348b10791def108d1ce`.
- Remote branches inspected: `origin/master`, `origin/portfolio/account-rename-sifr-salahy`, and `origin/portfolio/account-sifr-dev`.
- Baseline had no CI, no build system, and no separate test harness. Its in-source self-test covered four ASCII vectors only.
- Baseline defects confirmed by inspection: `fread()` errors were treated as EOF, arguments after the input path were ignored, `--selftest` accepted trailing arguments, and a compiled executable was tracked.

## Test coverage

- FIPS 180-4 one-shot and streaming vectors: empty, `abc`, the 448-bit and 896-bit multi-block messages, and one million `a` bytes.
- Every split of the FIPS messages; byte-at-a-time hashes for sizes 0–257; every split of a 1025-byte deterministic binary message; explicit embedded-NUL, `0x80`, and `0xff` bytes.
- Const/repeatable `finish()`, continued updates after `finish()`, copies, and empty-null versus invalid nonempty-null API calls.
- Deterministic random `hashlib` differential tests over lengths 0–257, block/read-buffer boundaries, 100 randomized lengths, one million bytes, and 8 MiB + 137 bytes. Every case checks both stdin and a real file.
- CLI implicit/explicit stdin, binary files and filenames with spaces, large I/O, invalid commands/arity/options, nonexistent inputs, directory and `/proc/self/mem` read failures, a write-only stdin descriptor, and `/dev/full` output failure.
- GCC and Clang release builds with strict warnings as errors; GCC debug ASan+UBSan; install/package version fixed at 0.1.0.

## Local results

Toolchain: GCC 16.2.1, Clang 23.1.5, CMake 4.5.0, and Python 3.14.10.

Each configuration below was built with `-DSIFR_WARNINGS_AS_ERRORS=ON`, then run with `ctest --output-on-failure`:

| Configuration | Result | CTest time |
| --- | --- | --- |