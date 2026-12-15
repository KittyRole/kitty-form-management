#!/usr/bin/env bash
# Package a Flutter Linux release bundle as .deb and .tar.gz using only
# standard tools (dpkg-deb, tar).
#   packaging/linux/build_packages.sh <bundle-dir> <version> <out-dir>
set -euo pipefail
BUNDLE=$1 VERSION=$2 OUT=$3
NAME=kitty-form-management
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# --- tar.gz (portable: extract and run ./kitty_form_management) ---
mkdir -p "$WORK/tar/$NAME-$VERSION"
cp -r "$BUNDLE"/. "$WORK/tar/$NAME-$VERSION/"
tar -C "$WORK/tar" -czf "$OUT/$NAME-$VERSION-linux-x64.tar.gz" "$NAME-$VERSION"

# --- .deb ---
D="$WORK/deb"
mkdir -p "$D/DEBIAN" "$D/opt/$NAME" "$D/usr/bin" \
  "$D/usr/share/applications" "$D/usr/share/icons/hicolor/192x192/apps"
cp -r "$BUNDLE"/. "$D/opt/$NAME/"
ln -s "/opt/$NAME/kitty_form_management" "$D/usr/bin/$NAME"
sed "s|^Exec=.*|Exec=/usr/bin/$NAME|" "$ROOT/packaging/linux/$NAME.desktop" \
  > "$D/usr/share/applications/$NAME.desktop"
cp "$ROOT/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png" \
  "$D/usr/share/icons/hicolor/192x192/apps/$NAME.png"
cat > "$D/DEBIAN/control" <<CTRL
Package: $NAME
Version: $VERSION
Section: office
Priority: optional
Architecture: amd64
Depends: libgtk-3-0
Maintainer: kittyrole
Description: Kitty Form Management
 Local, encrypted form manager.
CTRL
find "$D" -type d -exec chmod 755 {} +
chmod -R go-w "$D"
dpkg-deb --root-owner-group --build "$D" "$OUT/${NAME}_${VERSION}_amd64.deb" >/dev/null
ls -la "$OUT"
