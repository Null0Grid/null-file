#!/bin/bash
# Build every release file into dist/. Same input, same bytes.
# Needs dpkg-deb and rpmbuild. The program is Python, so one file covers every CPU.
set -euo pipefail
cd "$(dirname "$0")/.."
N=null-file-phosphor
V=$(sed -n 's/^VERSION = "\(.*\)"/\1/p' nf)
export SOURCE_DATE_EPOCH=${SOURCE_DATE_EPOCH:-$(git log -1 --format=%ct -- .)} TZ=UTC
rm -rf dist; mkdir dist; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; umask 022

# source and archive in one
D=$T/$N-$V; mkdir -p "$D/packaging"
cp nf install.sh README.md LICENSE CHANGELOG.md "$D/"; cp packaging/$N.{svg,desktop} "$D/packaging/"
chmod -R u=rwX,go=rX "$D"
tar --sort=name --owner=0 --group=0 --numeric-owner --mtime="@$SOURCE_DATE_EPOCH" -C "$T" -c "$N-$V" | gzip -9n > "dist/$N-$V.tar.gz"
SUM=$(sha256sum "dist/$N-$V.tar.gz" | cut -d' ' -f1)

# .deb
R=$T/deb; DESTDIR=$R PREFIX=/usr ./install.sh >/dev/null; mkdir "$R/DEBIAN"
mv "$R/usr/share/doc/$N/LICENSE" "$R/usr/share/doc/$N/copyright"
cat > "$R/DEBIAN/control" <<C
Package: $N
Version: $V
Architecture: all
Maintainer: Null Labs <volosteele55@proton.me>
Depends: python3 (>= 3.9)
Recommends: ffmpeg
Section: utils
Priority: optional
Homepage: https://nullgrid.dev/phosphor.html
Description: Null File Phosphor, a file manager for the terminal
 Keyboard file manager with a preview pane. Installs next to Null File Neon,
 the graphical type, and doesn't replace it.
C
find "$R" -exec touch -hd "@$SOURCE_DATE_EPOCH" {} +
dpkg-deb --root-owner-group -Zxz -b "$R" "dist/${N}_${V}_all.deb" >/dev/null

# .rpm
mkdir -p "$T/rpm/SOURCES"; cp "dist/$N-$V.tar.gz" "$T/rpm/SOURCES/"
cat > "$T/$N.spec" <<S
Name: $N
Version: $V
Release: 1
Summary: Null File Phosphor, a file manager for the terminal
License: GPL-3.0-only
URL: https://nullgrid.dev/phosphor.html
Source0: $N-$V.tar.gz
BuildArch: noarch
Requires: python3 >= 3.9
Recommends: python3-curses
Recommends: /usr/bin/ffmpeg
AutoReqProv: no
%global __brp_mangle_shebangs %{nil}
%description
Keyboard file manager with a preview pane. Installs next to Null File Neon,
the graphical type, and doesn't replace it.
%prep
%setup -q
%build
%install
DESTDIR=%{buildroot} PREFIX=/usr ./install.sh
%files
/usr/bin/nf
/usr/bin/$N
/usr/share/applications/$N.desktop
/usr/share/icons/hicolor/scalable/apps/$N.svg
/usr/share/doc/$N
S
rpmbuild -bb --quiet --define "_topdir $T/rpm" --define "_build_id_links none" --define "_buildhost null" \
  --define "use_source_date_epoch_as_buildtime 1" --define "clamp_mtime_to_source_date_epoch 1" --target noarch "$T/$N.spec"
cp "$T"/rpm/RPMS/noarch/*.rpm dist/

# Arch
cat > dist/PKGBUILD <<P
# Maintainer: Null Labs <volosteele55@proton.me>
pkgname=$N
pkgver=$V
pkgrel=1
pkgdesc="Null File Phosphor, a file manager for the terminal"
arch=(any)
url="https://nullgrid.dev/phosphor.html"
license=(GPL-3.0-only)
depends=(python)
optdepends=('ffmpeg: pictures and video in the preview')
source=("https://github.com/Null0Grid/null-file/releases/download/phosphor-\$pkgver/$N-\$pkgver.tar.gz")
sha256sums=($SUM)
package() {
  cd "\$pkgname-\$pkgver"
  DESTDIR="\$pkgdir" PREFIX=/usr ./install.sh
}
P
(cd dist && sha256sum -- *.deb *.rpm *.tar.gz PKGBUILD > SHA256SUMS && cat SHA256SUMS)
