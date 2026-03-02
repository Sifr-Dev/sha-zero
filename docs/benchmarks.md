# Benchmarks

Single-threaded SHA-256 over a 512 MiB file of zero bytes, best of three runs,
warm page cache. The times include reading the file and writing the digest.

- **Machine:** AMD Ryzen 7 7435HS (8 cores, 16 threads, `sha_ni` present),
  15 GiB RAM, Linux 7.3.6-zen1-1-zen. GCC 16.2.1, CMake 4.5.1, release build.
- **Workload:** `dd if=/dev/zero of=bench.bin bs=1M count=512`.
- **Method:** `/usr/bin/time -f "%e s %M KB"`, three runs each, and the two
  digests checked to be equal.

| Tool | Best time | Peak RSS | Effective throughput |
|---|---|---|---|
| `sifr-crypt` (this tree, scalar C++) | 1.56 s | 4.0 MB | ≈ 328 MiB/s |
| `sha256sum` (GNU coreutils 9.12, SHA-NI) | 0.30 s | 8.5 MB | ≈ 1707 MiB/s |

Both printed the same digest:

```text
9acca8e8c22201155389f65abbf6bc9723edc7384ead80503839f49dcc56d767
```

The reference uses the CPU's SHA extensions; this implementation is portable
scalar code. The gap measures the missing hardware acceleration, not a
correctness difference.

To repeat it:

```sh
dd if=/dev/zero of=bench.bin bs=1M count=512
/usr/bin/time -f "%e s %M KB" ./build/sifr-crypt sha256 bench.bin
/usr/bin/time -f "%e s %M KB" sha256sum bench.bin
```
