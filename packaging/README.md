# Distribution packaging

Source recipes for sha-zero, the SHA-256 implementation that installs the
`sifr-crypt` command. The package is named `sha-zero` in every channel; the
installed command keeps its upstream name.

| Item | Value |
|---|---|
| Version | `0.1.0` |
| Release tag | `v0.1.0` (annotated, exists) |
| Tag tarball | https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v0.1.0.tar.gz |
| Tarball SHA-256 | `b5a12fb6d563302267b61eb3cb88447a1ed43513ca1260acff000342bfd6ff84` |
| Tarball SHA-512 | `cdc30b50090fd74dfed06e8fce12e0855db2a0bd53cdeee504dca9c751b0b1aef25f7ab2a279818926f9273eea1a1721b81668e96dd129dc13b31ae55b114960` |
| Tarball BLAKE2B | `db92bf407e6b7f828bfa339c7eb50d53fd62827869d89c5988f674108b0a98f25ce0b143a5c9295bb564bfc7dda82a4566a337ab39962ab44958a1dba592f0a4` |
| Nix NAR hash | `sha256-VE8AI5ahuHofyrRoFnYEG3i5kYMZ33Pmrr6uJKN/iLM=` |
| Archive root | `sha-zero-0.1.0` |
| Installed command | `/usr/bin/sifr-crypt` |

## What each channel builds from

| Channel | Source | Recipe |
|---|---|---|
| Debian | the repository working tree, with `packaging/debian` linked as `debian/` | `debian/` |
| Fedora | the `v0.1.0` tag tarball (`Source0`) | `fedora/sha-zero.spec` |
| openSUSE | the `v0.1.0` tag tarball (`Source0`) | `opensuse/sha-zero.spec` |
| Gentoo | the `v0.1.0` tag tarball (`SRC_URI`) | `gentoo/sha-zero-0.1.0.ebuild` |
| Nix | the `v0.1.0` tag tarball through `fetchFromGitHub` | `nix/default.nix` |

All channels use upstream's own CMake install rules, so the payload is the
command, the `sifr::sha256` static library, the header and the CMake target
export. Distribution builds pass `-DSIFR_WARNINGS_AS_ERRORS=OFF`; upstream CI
keeps `-Werror` on for every push.

### The tag is older than `main`

`v0.1.0` points at commit `daa5dcf`, 25 commits behind `main`. The commits
after the tag add the documentation, the brand assets, the Arabic README, the
release workflow and the CMake package config file; `main.cpp`, `src/` and
`include/` are unchanged. The tag tarball therefore contains only
`docs/verification.md` under `docs/`, no `README.ar.md`, no architecture,
limits or benchmark pages, no `assets/`, and no `sifr-cryptConfig.cmake`.

The tag-based recipes above reference only files that exist in the tag. The
Debian package is built from the repository tree, so its payload has the newer
`sifr-cryptConfig.cmake` and `sifr-cryptConfigVersion.cmake` and its docs carry
`README.md` only. A new tag taken from `main` is required before all channels
produce byte-identical installed content.

## Debian

```sh
ln -s packaging/debian debian
dpkg-buildpackage -b -us -uc -d
rm debian
```

`dpkg-buildpackage` only looks in `./debian`, which is why the recipe lives
under `packaging/` and is linked into place. The binary-only build produces
`../sha-zero_0.1.0-1_amd64.deb`. Drop `-d` on a Debian host after installing
the declared `Build-Depends` (`cmake`, `g++`, `python3`); `-d` is only there so
the build also runs on hosts that do not register their toolchain with dpkg.

`debian/source/format` is `3.0 (quilt)`. A source upload would additionally
need `../sha-zero_0.1.0.orig.tar.gz`; a binary build does not.

Verify:

```sh
dpkg-deb -I ../sha-zero_0.1.0-1_amd64.deb
dpkg-deb -c ../sha-zero_0.1.0-1_amd64.deb
root=$(mktemp -d)
dpkg-deb -x ../sha-zero_0.1.0-1_amd64.deb "$root"
printf 'abc' | "$root/usr/bin/sifr-crypt" sha256
# ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
```

`debian/rules` calls `dpkg-shlibdeps` when a Debian package database is
available. On Arch Linux, where this repository is also built, dpkg has no
database, so the recipe records the dependency bounds that
`readelf --version-info` reports for the same binary: `libc6 (>= 2.34)` and
`libstdc++6 (>= 13.1)`. On a Debian builder the first path runs and the control
file gets the distribution's own shlibs dependencies.

## Fedora and openSUSE

Both specs expect the tag tarball under the basename that `Source0` uses:

```sh
mkdir -p rpmbuild/{BUILD,BUILDROOT,RPMS,SOURCES,SPECS,SRPMS}
curl -L -o rpmbuild/SOURCES/v0.1.0.tar.gz \
  https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v0.1.0.tar.gz
rpmbuild -bb --define "_topdir $PWD/rpmbuild" packaging/fedora/sha-zero.spec
# or packaging/opensuse/sha-zero.spec
```

The specs use explicit CMake commands rather than `%cmake` so the same recipe
also builds on a host without the distribution macro packages; the specs call
`ctest` directly instead of relying on a `%ctest` macro. Add `--nodeps` when the
host dependency database does not know `cmake`, `gcc-c++` and `python3`.

Verify and install into a temporary root:

```sh
rpm -qpl rpmbuild/RPMS/x86_64/sha-zero-0.1.0-1.x86_64.rpm
rpm -qp --requires rpmbuild/RPMS/x86_64/sha-zero-0.1.0-1.x86_64.rpm
root=$(mktemp -d)
sudo rpm --root "$root" --dbpath /var/lib/rpm --initdb
sudo rpm --root "$root" --dbpath /var/lib/rpm \
  -ivh --nodeps --nosignature \
  rpmbuild/RPMS/x86_64/sha-zero-0.1.0-1.x86_64.rpm \
  rpmbuild/RPMS/x86_64/sha-zero-devel-0.1.0-1.x86_64.rpm
printf 'abc' | "$root/usr/bin/sifr-crypt" sha256
```

Fedora uses `Release: 1%{?dist}`; openSUSE uses `Release: 0`, as an OBS new
package should. The `-devel` subpackage carries the header, the static library
and the CMake export and requires the exact main package.

## Gentoo

Files: `gentoo/sha-zero-0.1.0.ebuild` and its `gentoo/Manifest`. The ebuild
uses `EAPI=8`, inherits `cmake`, runs the CTest suites through the eclass
`src_test` phase, installs the upstream layout and adds `README.md` as a doc.
`SRC_URI` is the tag tarball, renamed to `${P}.tar.gz`; `S` names the GitHub
archive root.

The Manifest records both the tarball and the ebuild:

```sh
sha512sum sha-zero-0.1.0.tar.gz
b2sum -l 512 sha-zero-0.1.0.tar.gz
```

To build, place the directory in an overlay category (or use it as a local
overlay) so Portage can resolve `dev-lang/python` and `sys-devel/cmake`, then:

```sh
ebuild sha-zero-0.1.0.ebuild clean test install
```

There is no Portage installation on this host, so the ebuild was not executed
here. Its syntax was checked with `bash -n`, and its `SRC_URI` and Manifest
hashes were checked against the downloaded tag tarball.

## Nix

`nix/default.nix` is written in `callPackage` form, so it can be submitted as
`pkgs/by-name/sh/sha-zero/package.nix`. `nix/eval.nix` calls it against a pinned
nixpkgs revision; sha-zero itself carries no flake or channel pin, so the pin
is the same revision the sibling Tachyon recipe uses
(`2786a2a72088ecf32aea5b3ec52099e6a7cff78f`).

```sh
nix-build packaging/nix/eval.nix
printf 'abc' | ./result/bin/sifr-crypt sha256
# ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
```

Or with any nixpkgs that provides a C++17 compiler and CMake 3.16 or newer:

```sh
nix-build -E 'with import <nixpkgs> {}; callPackage ./packaging/nix/default.nix {}'
```

The source is the tag tarball, and `hash` is the NAR hash of its unpacked
contents, which is what `fetchFromGitHub` records. The build runs the unit,
differential and CLI suites, so `python3` is a native check input.

## Release state

- `v0.1.0` exists and the recipes pin its tarball. Do not move or retag it: the
  Gentoo Manifest and the Nix hash would have to be recomputed.
- Nothing here has been submitted to AUR or any distribution, and no tag or
  release was created or published by this packaging work.
- Verified locally: Debian `.deb` built with `dpkg-buildpackage`, inspected
  with `dpkg-deb -I`/`-c`, installed into a temporary dpkg root, run on the
  empty and `abc` digests, and consumed through its CMake package. Fedora RPM
  built with `rpmbuild`, inspected with `rpm -qpl`/`-qp --requires`, installed
  into a temporary rpm root and run on the same digests. openSUSE RPM built and
  its file list and requirements checked. Nix derivation built and tested with
  `nix-build`.
- Pending: executing the ebuild under Portage (no Portage here), installing the
  openSUSE RPM (it was built but not installed), signing, lintian/rpmlint runs,
  non-x86_64 architectures, and a tag from `main` so every channel installs the
  same documentation and CMake package config.
