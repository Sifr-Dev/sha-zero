# Benchmarks

**English** | [العربية](ar/benchmarks.md)

SHA-256 over a 512 MiB file of zero bytes, best of three runs, warm page cache.
Each run includes opening and reading the file and writing the digest.

- **Machine:** AMD Ryzen 7 7435HS, 8 cores and 16 threads, `sha_ni` available,
  15 GiB RAM, Linux 7.3.6-zen1-1-zen.
- **Toolchain:** GCC 16.2.1, CMake 4.5.1, release build with warnings as errors.
- **Workload:** `dd if=/dev/zero of=bench.bin bs=1M count=512`.
- **Method:** `/usr/bin/time -f "%e s %M KB"` for three runs of each tool. The
  digest was compared between the tools and across runs.

| Tool | Best time | Peak RSS | Effective throughput |
|---|---|---|---|
| `sifr-crypt` (this tree, scalar C++) | 1.53 s | 3.7 MB | about 335 MiB/s |
| `sha256sum` (GNU coreutils 9.12, SHA-NI) | 0.28 s | 4.4 MB | about 1830 MiB/s |

Both tools printed the same digest on every run:

```text
9acca8e8c22201155389f65abbf6bc9723edc7384ead80503839f49dcc56d767
```

The ratio is 5.5 to 1. GNU `sha256sum` uses the CPU's SHA extensions. This
implementation is portable scalar code, so the gap measures the missing
hardware path, not a difference in the result. A scalar implementation on a CPU
without SHA-NI does not face the same gap.

To repeat it:

```sh
dd if=/dev/zero of=bench.bin bs=1M count=512
/usr/bin/time -f "%e s %M KB" ./build/sifr-crypt sha256 bench.bin
/usr/bin/time -f "%e s %M KB" sha256sum bench.bin
```

The CLI hashes one input at a time on one thread. Throughput on small inputs is
dominated by process start-up rather than the compression function, so this
measurement uses a file large enough for the hash loop to dominate.
