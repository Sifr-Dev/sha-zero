# sha-zero, built from the v0.1.0 tag tarball.
#
# The hash is the NAR hash of the unpacked GitHub archive, which is what
# fetchFromGitHub expects. It is the same archive the Gentoo Manifest records
# and whose sha256 is b5a12fb6d563302267b61eb3cb88447a1ed43513ca1260acff000342bfd6ff84.

{
  lib,
  stdenv,
  cmake,
  fetchFromGitHub,
  python3,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "sha-zero";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "Sifr-Dev";
    repo = "sha-zero";
    tag = "v${finalAttrs.version}";
    hash = "sha256-VE8AI5ahuHofyrRoFnYEG3i5kYMZ33Pmrr6uJKN/iLM=";
  };

  nativeBuildInputs = [ cmake ];
  nativeCheckInputs = [ python3 ];
  doCheck = true;

  cmakeFlags = [
    "-DBUILD_TESTING=ON"
    # Distributions build with -Werror off; upstream CI keeps it on.
    "-DSIFR_WARNINGS_AS_ERRORS=OFF"
  ];

  meta = {
    description = "SHA-256 from FIPS 180-4 in C++17 with no crypto dependencies";
    homepage = "https://github.com/Sifr-Dev/sha-zero";
    license = lib.licenses.mit;
    mainProgram = "sifr-crypt";
    platforms = lib.platforms.unix;
  };
})
