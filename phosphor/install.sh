#!/bin/sh
# Install into PREFIX (default ~/.local). System wide: sudo PREFIX=/usr/local ./install.sh
# Remove again with: ./install.sh --remove
set -eu
cd "$(dirname "$0")"
P="${DESTDIR:-}${PREFIX:-$HOME/.local}"
N=null-file-phosphor
if [ "${1:-}" = --remove ]; then
  rm -f "$P/bin/nf" "$P/bin/$N" "$P/share/applications/$N.desktop" "$P/share/icons/hicolor/scalable/apps/$N.svg" \
    "$P/share/doc/$N/README.md" "$P/share/doc/$N/LICENSE"
  rmdir "$P/share/doc/$N" 2>/dev/null || true
  echo "removed from $P"; exit 0
fi
install -Dm755 nf "$P/bin/nf"
ln -sfn nf "$P/bin/$N"
install -Dm644 packaging/$N.desktop "$P/share/applications/$N.desktop"
install -Dm644 packaging/$N.svg "$P/share/icons/hicolor/scalable/apps/$N.svg"
install -Dm644 README.md "$P/share/doc/$N/README.md"
install -Dm644 LICENSE "$P/share/doc/$N/LICENSE"
echo "installed in $P - start it with: nf"
