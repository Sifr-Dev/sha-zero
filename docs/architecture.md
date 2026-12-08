# Architecture

**English** | [العربية](ar/architecture.md)

sha-zero is one translation unit of SHA-256, `src/sha256.cpp`, behind one public
header, `include/sifr/sha256.h`. The command in `main.cpp` is a thin layer that
feeds bytes to the same class the library exposes. There is no compression
library, no OpenSSL, no platform crypto call, and no allocation on the hash
path.

SHA-256 consumes a message in 512-bit blocks and keeps 256 bits of state. Four
pieces produce the digest: the initial state, the padding rule, the message
schedule, and the compression function. All four follow FIPS 180-4 directly, and
the constants below are copied from the standard rather than generated at
runtime.

## State and block size

The state is eight 32-bit words, `state_[0]` through `state_[7]`. A new hash
starts from the initial values in FIPS 180-4 section 5.3.3:

| Word | Initial value |
|---|---|
| `H0` | `0x6a09e667` |
| `H1` | `0xbb67ae85` |
| `H2` | `0x3c6ef372` |
| `H3` | `0xa54ff53a` |
| `H4` | `0x510e527f` |
| `H5` | `0x9b05688c` |
| `H6` | `0x1f83d9ab` |
| `H7` | `0x5be0cd19` |

The class buffers 64 bytes, `buffer_`, and counts the total input in
`total_size_`. `update()` first fills any partial buffer, then hashes whole
blocks directly from the caller's memory, then copies the remainder into the
buffer. `process_block()` is called only with a full 64-byte block and is
`noexcept`.

The counter is a 64-bit byte count. FIPS 180-4 limits the message to fewer than
2^64 bits, so `update()` rejects input that would push the total past
`UINT64_MAX / 8` with `std::length_error`. A null pointer is accepted when the
size is zero and rejected with `std::invalid_argument` when it is not.

## Padding

`finish()` follows section 5.1.1 and works on a copy of the object. The original
can keep receiving `update()` calls, and any number of `finish()` or
`hexdigest()` calls return the same digest.

1. Append a single `0x80` byte.
2. Append zero bytes until the block is 56 bytes long.
3. Append the message length in bits as a 64-bit big-endian integer.

If the `0x80` lands at or beyond byte 56, the padding spills into a second
block, which is hashed before the length block. The final digest is the state
serialised as eight big-endian 32-bit words, 32 bytes in total.

## Message schedule

Each 64-byte block is read as sixteen big-endian 32-bit words, `W[0]` to
`W[15]`. The schedule expands them to sixty-four words:

```text
W[t] = sigma1(W[t-2]) + W[t-7] + sigma0(W[t-15]) + W[t-16]    for 16 <= t < 64
```

with the two mixing functions from section 4.1.2:

```text
sigma0(x) = ROTR(x,  7) XOR ROTR(x, 18) XOR SHR(x,  3)
sigma1(x) = ROTR(x, 17) XOR ROTR(x, 19) XOR SHR(x, 10)
```

`ROTR` is a 32-bit rotate right and `SHR` is a logical shift right. The schedule
runs once per block; the expansion is not kept between blocks.

## Compression function

The block is compressed in 64 rounds. The working variables `a` through `h`
start from the current state. For round `t`, with `K[t]` from the 64 constants
in section 4.2.2:

```text
Sigma1(e) = ROTR(e, 6) XOR ROTR(e, 11) XOR ROTR(e, 25)
Ch(e,f,g) = (e AND f) XOR ((NOT e) AND g)
T1        = h + Sigma1(e) + Ch(e,f,g) + K[t] + W[t]

Sigma0(a) = ROTR(a, 2) XOR ROTR(a, 13) XOR ROTR(a, 22)
Maj(a,b,c) = (a AND b) XOR (a AND c) XOR (b AND c)
T2        = Sigma0(a) + Maj(a,b,c)

h = g;  g = f;  f = e;  e = d + T1
d = c;  c = b;  b = a;  a = T1 + T2
```

All additions are modulo 2^32, which unsigned 32-bit arithmetic gives for free.
After the sixty-fourth round the eight working variables are added into the
state, word by word. The next block starts from the updated state.

The rotate function is a single expression over unsigned integers,
`(value >> count) | (value << (32 - count))`, with `count` always between 2 and
25. Shifts by a full word never occur, so the shift is defined.

## API surface

`sifr::Sha256` has value semantics and is copyable. Copies hash independently.

| Member | Contract |
|---|---|
| `update(const void*, size_t)` | Absorbs bytes, may be called any number of times, throws on a null pointer with nonzero size or on overflow of the length limit |
| `finish() const noexcept` | Returns `std::array<uint8_t, 32>`, repeatable, does not consume state |
| `hexdigest() const` | Returns 64 lowercase hex characters, repeatable |
| `hash(...)`, `hexdigest(...)` | One-shot static helpers over a contiguous buffer |

No function allocates except `hexdigest()`, which builds its 64-character
`std::string`.

## Command

`main.cpp` accepts exactly `sifr-crypt sha256 [file|-]`. It reads in 64 KiB
chunks with `fread`, hashes each chunk, and writes the lowercase digest followed
by a newline. `-` and a missing path both mean standard input. Open, read,
close, and write failures print `sifr-crypt: ...` to standard error and return
1. A usage error returns 2. The binary flushes the output stream and checks its
state, so a full disk is an error rather than a silent success.
