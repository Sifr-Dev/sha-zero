# Distribution packaging

Source recipes for sha-zero, the SHA-256 implementation that installs the
`sifr-crypt` command. The package is named `sha-zero` in every channel; the
installed command keeps its upstream name.

| Item | Value |
|---|---|
| Version | `0.2.0` |
| Release tag | `v0.2.0` (annotated) |
| Tag tarball | https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v0.2.0.tar.gz |
| Tarball SHA-256 | `323b0369ca3d15833a0f83d3dbc8fbb38fc6c6d416a773d890b3976d23143c70` |
| Tarball SHA-512 | `b35bbd0187b4748b0786b4284e47ba3edfb51a03dcd4c63a94719c10373887ff4677e087bd5f5d2fb6cc05ca3f203fbb14ff6c6b238b2bd79ad761da14ddb452` |
| Tarball BLAKE2B | `d758391f2651808434b0e90be6a4da275991cd7df8223df7584815f51ad521d4ca723e0831b5d8cd3c8554b1c0a3403a2733d68dd085fdb4edf6195704ad5acd` |
| Tarball size | `36497` bytes |
| Nix NAR hash | `sha256-JBT45QIiksdG5uDaFNGo3vwBDlPnhJp38lCa4Rweepk=` |
| Archive root | `sha-zero-0.2.0` |
| Installed command | `/usr/bin/sifr-crypt` |

## What each channel builds from

| Channel | Source | Recipe |
|---|---|---|
| Debian | the checkout at the `v0.2.0` release commit, with `packaging/debian` linked as `debian/` | `debian/` |
| Fedora | the `v0.2.0` tag tarball (`Source0`) | `fedora/sha-zero.spec` |
| openSUSE | the `v0.2.0` tag tarball (`Source0`) | `opensuse/sha-zero.spec` |
| Gentoo | the `v0.2.0` tag tarball (`SRC_URI`) | `gentoo/sha-zero-0.2.0.ebuild` |
| Nix | the `v0.2.0` tag tarball through `fetchFromGitHub` | `nix/default.nix` |

All channels use upstream's own CMake install rules, so the payload is the
command, the `sifr::sha256` static library, the header and the CMake package
config (`sifr-cryptConfig.cmake`, `sifr-cryptConfigVersion.cmake` and the
exported target). Distribution builds pass `-DSIFR_WARNINGS_AS_ERRORS=OFF`;
upstream CI keeps `-Werror` on for every push.

## Same content in every channel

The earlier tag predates the CMake package config, the Arabic README, the
documentation set and the release workflow, so recipes that pinned its tarball
shipped less than the Debian recipe, which builds the tree. `v0.2.0` is the
first tag cut from `main` after those files landed, so its tarball and the
release commit carry the same `README.md`, `README.ar.md`, `docs/` and `cmake/`
content. The only tracked difference between the tag and the packaging commit is
under `packaging/`, which no package installs.

The earlier tag stays where it is. It is historical; never move or retag it.

## Debian

```sh
ln -s packaging/debian debian
dpkg-buildpackage -b -us -uc -d
rm debian
```

`dpkg-buildpackage` only looks in `./debian`, which is why the recipe lives
under `packaging/` and is linked into place. The binary-only build produces
`../sha-zero_0.2.0-1_amd64.deb`. Drop `-d` on a Debian host after installing
the declared `Build-Depends` (`cmake`, `g++`, `python3`); `-d` is only there so
the build also runs on hosts that do not register their toolchain with dpkg.

`debian/rules` reads the version from `debian/changelog` and fails the build if
it disagrees with `PROJECT_VERSION` in `CMakeLists.txt`, so a changelog entry
that lags the tree is caught before anything is installed.

`debian/source/format` is `3.0 (quilt)`. A source upload would additionally
need `../sha-zero_0.2.0.orig.tar.gz`; a binary build does not.

The package installs `README.md`, `README.ar.md`, `CHANGELOG.md` and `docs/`
under `/usr/share/doc/sha-zero/`, matching the documents in the tag tarball.

Verify:

```sh
dpkg-deb -I ../sha-zero_0.2.0-1_amd64.deb
dpkg-deb -c ../sha-zero_0.2.0-1_amd64.deb
root=$(mktemp -d)
dpkg-deb -x ../sha-zero_0.2.0-1_amd64.deb "$root"
"$root/usr/bin/sifr-crypt" --version
# sifr-crypt 0.2.0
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
curl -L -o rpmbuild/SOURCES/v0.2.0.tar.gz \
  https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v0.2.0.tar.gz
rpmbuild -bb --define "_topdir $PWD/rpmbuild" packaging/fedora/sha-zero.spec
# or packaging/opensuse/sha-zero.spec
```

The specs use explicit CMake commands rather than `%cmake` so the same recipe
also builds on a host without the distribution macro packages; the specs call
`ctest` directly instead of relying on a `%ctest` macro. `%check` also compares
`sifr-crypt --version` with `%{version}`, so a spec that lags upstream fails
instead of shipping the wrong binary. Add `--nodeps` when the host dependency
database does not know `cmake`, `gcc-c++` and `python3`.

Verify and install into a temporary root:

```sh
rpm -qpl rpmbuild/RPMS/x86_64/sha-zero-0.2.0-1.x86_64.rpm
rpm -qp --requires rpmbuild/RPMS/x86_64/sha-zero-0.2.0-1.x86_64.rpm
root=$(mktemp -d)
sudo rpm --root "$root" --dbpath /var/lib/rpm --initdb
sudo rpm --root "$root" --dbpath /var/lib/rpm \
  -ivh --nodeps --nosignature \
  rpmbuild/RPMS/x86_64/sha-zero-0.2.0-1.x86_64.rpm \
  rpmbuild/RPMS/x86_64/sha-zero-devel-0.2.0-1.x86_64.rpm
"$root/usr/bin/sifr-crypt" --version
# sifr-crypt 0.2.0
printf 'abc' | "$root/usr/bin/sifr-crypt" sha256
```

Fedora uses `Release: 1%{?dist}`; openSUSE uses `Release: 0`, as an OBS new
package should. The `-devel` subpackage carries the header, the static library
and the CMake export and requires the exact main package.

## Gentoo

Files: `gentoo/sha-zero-0.2.0.ebuild` and its `gentoo/Manifest`. The ebuild
uses `EAPI=8`, inherits `cmake`, runs the CTest suites through the eclass
`src_test` phase, installs the upstream layout and adds both READMEs, the
changelog and every page under `docs/` as docs. `SRC_URI` is the tag tarball,
renamed to `${P}.tar.gz`; `S` names the GitHub archive root.

Regenerate the Manifest from the published tag tarball, never from a working
tree archive:

```sh
curl -L -o sha-zero-0.2.0.tar.gz \
  https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v0.2.0.tar.gz
sha256sum sha-zero-0.2.0.tar.gz
# 323b0369ca3d15833a0f83d3dbc8fbb38fc6c6d416a773d890b3976d23143c70
sha512sum sha-zero-0.2.0.tar.gz
b2sum -l 512 sha-zero-0.2.0.tar.gz
wc -c < sha-zero-0.2.0.tar.gz
# 36497
```

To build, place the directory in an overlay category (or use it as a local
overlay) so Portage can resolve `dev-lang/python` and `sys-devel/cmake`, then:

```sh
ebuild sha-zero-0.2.0.ebuild clean test install
```

There is no Portage installation on this host, so the ebuild was not executed
here. Its syntax was checked with `bash -n`, and its `SRC_URI`, `S` and
Manifest hashes were checked against the downloaded tag tarball.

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
contents, which is what `fetchFromGitHub` records. It was recomputed from the
published `v0.2.0` tarball with `nix hash path` and converted to SRI:

```sh
tar -xzf v0.2.0.tar.gz
nix --extra-experimental-features nix-command hash path --type sha256 sha-zero-0.2.0
# sha256-JBT45QIiksdG5uDaFNGo3vwBDlPnhJp38lCa4Rweepk=
```

The build runs the unit, differential and CLI suites, so `python3` is a native
check input. This host's Nix store is owned by root and the recipe was not
rebuilt here; `nix-build` stops at
`opening lock file "/nix/var/nix/db/big-lock": Permission denied`. The earlier
build of the same derivation shape was done on a host with store access.

## Release state

- `v0.2.0` is the release every recipe pins. Earlier tags remain for history
  and no recipe references them.
- Nothing here has been submitted to AUR or any distribution.
- Verified locally: Debian `.deb` built with `dpkg-buildpackage`, inspected with
  `dpkg-deb -I`/`-c`, extracted into a temporary root, checked for
  `sifr-crypt 0.2.0` and the empty and `abc` digests, and consumed through its
  CMake package. Fedora RPM built with `rpmbuild` from the tag tarball,
  inspected with `rpm -qpl`/`-qp --requires`, installed into a temporary rpm
  root and checked the same way. openSUSE RPM built and its file list and
  requirements checked. The Nix `hash` was recomputed from the published tag
  tarball; the derivation was not rebuilt because this host's Nix store is
  root-only.
- Pending: executing the ebuild under Portage (no Portage here), signing,
  lintian/rpmlint runs, and non-x86_64 architectures.
