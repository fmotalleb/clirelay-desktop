#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
case "$(uname -m)" in
  x86_64) arch=amd64; target=x64 ;;
  aarch64) arch=arm64; target=arm64 ;;
  *) echo 'Unsupported architecture' >&2; exit 1 ;;
esac
version=$(awk '/^version:/{print $2}' pubspec.yaml | cut -d+ -f1)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
install -d "$stage/DEBIAN" "$stage/opt/clirelay-companion" build/packages
cp -a "build/linux/$target/release/bundle/." "$stage/opt/clirelay-companion/"
install -Dm644 assets/app.png "$stage/usr/share/icons/hicolor/512x512/apps/dev.fmotalleb.clirelay_companion.png"
install -Dm644 packaging/linux/dev.fmotalleb.clirelay_companion.desktop "$stage/usr/share/applications/dev.fmotalleb.clirelay_companion.desktop"
cat > "$stage/DEBIAN/control" <<EOF
Package: clirelay-companion
Version: ${version/-/\~}
Architecture: $arch
Maintainer: CLIRelay Companion contributors <fmotalleb@users.noreply.github.com>
Section: utils
Priority: optional
Depends: libgtk-3-0 | libgtk-3-0t64, libsecret-1-0, libnotify4, libxi6, libx11-6, libstdc++6, xdg-utils
Recommends: gnome-keyring, libayatana-appindicator3-1, pkexec
Description: Desktop quota monitor and Codex integration for CLIRelay
EOF
chmod 755 "$stage"
chmod -R go-w "$stage"
output="build/packages/clirelay-companion-linux-$arch.deb"
dpkg-deb --root-owner-group --build "$stage" "$output"
sha256sum "$output"
