#!/bin/sh
# Builds dist/n9ctrl_<version>_all.deb. Usage: packaging/linux/build-deb.sh [version]
set -eu
cd "$(dirname "$0")/../.."
VERSION="${1:-1.0.0}"
VERSION="${VERSION#v}"
ROOT="$(mktemp -d)"
trap 'rm -rf "$ROOT"' EXIT
chmod 755 "$ROOT"

install -Dm644 n9core.py "$ROOT/usr/share/n9ctrl/n9core.py"
install -Dm755 linux/n9ctrl.py "$ROOT/usr/share/n9ctrl/linux/n9ctrl.py"
install -Dm644 linux/textos.py "$ROOT/usr/share/n9ctrl/linux/textos.py"
install -d "$ROOT/usr/share/n9ctrl/linux/qml" "$ROOT/usr/bin" "$ROOT/DEBIAN"
install -m644 linux/qml/* "$ROOT/usr/share/n9ctrl/linux/qml/"
install -m644 linux/icone.svg linux/N9Ctrl.colors "$ROOT/usr/share/n9ctrl/linux/"
install -d "$ROOT/usr/share/n9ctrl/ui/fonts"
install -m644 ui/fonts/* "$ROOT/usr/share/n9ctrl/ui/fonts/"
install -Dm644 linux/icone.svg "$ROOT/usr/share/icons/hicolor/scalable/apps/io.github.johnsigma.n9ctrl.svg"
ln -s ../share/n9ctrl/linux/n9ctrl.py "$ROOT/usr/bin/n9ctrl"
install -Dm644 packaging/linux/70-n9ctrl.rules "$ROOT/usr/lib/udev/rules.d/70-n9ctrl.rules"
install -Dm644 packaging/linux/io.github.johnsigma.n9ctrl.desktop \
  "$ROOT/usr/share/applications/io.github.johnsigma.n9ctrl.desktop"
install -Dm644 LICENSE "$ROOT/usr/share/doc/n9ctrl/copyright"

cat > "$ROOT/DEBIAN/control" <<EOF
Package: n9ctrl
Version: $VERSION
Architecture: all
Maintainer: johnsigma <johnsigma@users.noreply.github.com>
Section: sound
Priority: optional
Homepage: https://github.com/johnsigma/n9ctrl
Installed-Size: $(du -sk "$ROOT/usr" | cut -f1)
Depends: python3 (>= 3.10), python3-hid, python3-pyqt6, python3-pyqt6.qtqml, python3-pyqt6.qtquick, qml6-module-qtquick, qml6-module-qtquick-window, qml6-module-qtquick-layouts, qml6-module-qtquick-templates, qml6-module-qtquick-controls, qt6-svg-plugins, udev
Description: control the AKG N9 Hybrid headset through its USB dongle
 Native Qt app for noise control, audio and call settings and the
 battery level of the AKG N9 Hybrid. Unofficial project.
EOF

cat > "$ROOT/DEBIAN/postinst" <<'EOF'
#!/bin/sh
set -e
if [ "$1" = configure ] && [ -d /run/udev ]; then
  udevadm control --reload-rules || true
  udevadm trigger --action=add --subsystem-match=hidraw --property-match=ID_VENDOR_ID=0ecb || true
fi
EOF
chmod 755 "$ROOT/DEBIAN/postinst"

mkdir -p dist
dpkg-deb --root-owner-group --build "$ROOT" "dist/n9ctrl_${VERSION}_all.deb"
