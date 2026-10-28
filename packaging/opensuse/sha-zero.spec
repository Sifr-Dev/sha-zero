# openSUSE spec for sha-zero 0.1.0.
#
# The build is written with explicit CMake commands instead of %cmake so the
# same recipe also builds on a non-openSUSE host for verification. Upstream
# installs its static library and CMake package under the prefix, so the
# library lands in /usr/lib rather than /usr/lib64; the CMake package records
# that absolute path and consumers use it through the imported target.

Name:           sha-zero
Version:        0.1.0
Release:        0
Summary:        SHA-256 from FIPS 180-4 in C++17 with no crypto dependencies

License:        MIT
Group:          Development/Tools/Building
URL:            https://github.com/Sifr-Dev/sha-zero

# GitHub tag tarball. sha256 of v0.1.0:
# b5a12fb6d563302267b61eb3cb88447a1ed43513ca1260acff000342bfd6ff84
Source0:        %{url}/archive/refs/tags/v%{version}.tar.gz

BuildRequires:  cmake >= 3.16
BuildRequires:  gcc-c++
BuildRequires:  python3

%description
sha-zero implements SHA-256 from the FIPS 180-4 specification in portable
C++17. It links no cryptography library and makes no platform crypto calls.

The sifr-crypt command hashes one file or standard input and prints the
64-character lowercase hexadecimal digest.

%package devel
Summary:        Development files for %{name}
Group:          Development/Libraries/C and C++
Requires:       %{name}%{?_isa} = %{version}-%{release}

%description devel
Header, static library and CMake target export for %{name}. Consumers link
sifr::sha256 through the installed CMake files.

%prep
%setup -q -n sha-zero-%{version}

%build
cmake -S . -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=%{_prefix} \
    -DBUILD_TESTING=ON \
    -DSIFR_WARNINGS_AS_ERRORS=OFF
cmake --build build --parallel

%check
ctest --test-dir build --output-on-failure

%install
DESTDIR=%{buildroot} cmake --install build

%files
%license LICENSE
%doc README.md
%{_bindir}/sifr-crypt

%files devel
%{_includedir}/sifr/sha256.h
%{_prefix}/lib/libsifr_sha256.a
%{_prefix}/lib/cmake/sifr-crypt/

%changelog
* Thu Dec 03 2026 Mohamed Salahy <mohamedabdullahsalahy@proton.me> - 0.1.0-0
- Initial openSUSE packaging for upstream 0.1.0.
