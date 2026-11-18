# Copyright 2026 Mohamed Salahy
# Distributed under the terms of the GNU General Public License v2

EAPI=8

inherit cmake

DESCRIPTION="SHA-256 from FIPS 180-4 in C++17 with no crypto dependencies"
HOMEPAGE="https://github.com/Sifr-Dev/sha-zero"
SRC_URI="https://github.com/Sifr-Dev/sha-zero/archive/refs/tags/v${PV}.tar.gz -> ${P}.tar.gz"

LICENSE="MIT"
SLOT="0"
KEYWORDS="~amd64"

BDEPEND="dev-lang/python"

S="${WORKDIR}/sha-zero-${PV}"

src_configure() {
	local mycmakeargs=(
		-DBUILD_TESTING=ON
		# Distributions build with -Werror off so a new compiler warning
		# does not fail the package build. Upstream CI keeps it on.
		-DSIFR_WARNINGS_AS_ERRORS=OFF
	)

	cmake_src_configure
}

src_install() {
	cmake_src_install
	dodoc README.md README.ar.md CHANGELOG.md docs/*.md
}
