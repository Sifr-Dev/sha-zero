# Reproducible evaluation of packaging/nix/default.nix.
#
# sha-zero itself does not carry a flake or a channel pin. This file pins the
# same nixpkgs revision that the sibling Tachyon recipe uses, so the local
# check does not depend on whatever <nixpkgs> happens to be on the host.

let
  pkgs = import (fetchTarball "https://github.com/NixOS/nixpkgs/archive/2786a2a72088ecf32aea5b3ec52099e6a7cff78f.tar.gz") { };
in
pkgs.callPackage ./default.nix { }
