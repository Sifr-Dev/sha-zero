# Changelog

All notable changes to sha-zero are recorded here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses
[semantic versioning](https://semver.org/spec/v2.0.0.html).

## [0.2.0] - 2026-12-03

The first release cut from `main`. `v0.1.0` was tagged before the installable
CMake package, the Arabic README, the documentation set and the release
workflow existed, so its source tarball did not contain them. Every packaging
channel now builds from the same tree.

### Added

- An installable CMake package: `sifr-cryptConfig.cmake`,
  `sifr-cryptConfigVersion.cmake` and the exported `sifr::sha256` target, so a
  consumer can `find_package(sifr-crypt CONFIG REQUIRED)` and link the library
  from an install prefix. Covered by `tests/package-check.sh`.
- `README.ar.md`, an Arabic translation of the README, linked from the English
  one.
- Documentation set: `docs/architecture.md`, `docs/limits.md`,
  `docs/benchmarks.md`, and a rewritten `docs/verification.md` that records the
  measured test run, the installed file list and the consumer build.
- A tag-driven release workflow (`.github/workflows/release.yml`). On a `v*`
  tag it builds and tests the tree, produces a fully static and stripped Linux
  x86_64 binary, rejects a binary whose `--version` disagrees with the tag,
  checks the empty and `abc` digests, packages the binary with both READMEs and
  the licence, writes `SHA256SUMS`, and attaches both files to the GitHub
  Release.
- Brand assets under `assets/brand/`: the product mark and the horizontal
  lockups in light and dark variants.
- `project.json`, the project metadata manifest.
- Distribution recipes for Debian, Fedora, openSUSE, Gentoo and Nix under
  `packaging/`, all pinned to the `v0.2.0` tag tarball.

### Changed

- `sifr-crypt --version` now prints the CMake `PROJECT_VERSION` through a
  compile definition instead of a hard-coded string, so the reported version
  cannot drift from the project file or the tag.
- CI reads the version from `CMakeLists.txt` when it builds and uploads the
  release artifact, instead of repeating the number in the workflow.
- The READMEs describe the measured test run, the real build steps and the
  release artifacts rather than placeholders.
- The version is now `0.2.0` in `CMakeLists.txt`, the CLI, the tests, the docs
  and every packaging recipe.

## [0.1.0] - 2026-11-21

### Added

- SHA-256 implemented from FIPS 180-4 in portable C++17 with no linked crypto
  library and no platform crypto calls: the `sifr::sha256` streaming library
  and the `sifr-crypt sha256 [file|-]` command.
- Unit, differential and CLI test suites, registered with CTest.

[0.2.0]: https://github.com/Sifr-Dev/sha-zero/compare/v0.1.0...v0.2.0
[0.1.0]: https://github.com/Sifr-Dev/sha-zero/releases/tag/v0.1.0
