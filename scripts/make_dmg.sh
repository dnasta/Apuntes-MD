#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

VERSION="$(sed -n 's/.*MARKETING_VERSION: "\(.*\)"/\1/p' project.yml | head -1)"
VERSION="${VERSION:-1.0.0}"

if [ ! -d "build/ApuntesMD.app" ]; then
  ./scripts/build.sh
fi

DMG_PATH="build/ApuntesMD-${VERSION}.dmg"
STAGE="$(mktemp -d "${TMPDIR:-/tmp}/ApuntesMD-dmg.XXXXXX")"
VOLUME_DIR="$STAGE/ApuntesMD"

cleanup() {
  rm -rf "$STAGE"
}
trap cleanup EXIT

mkdir -p "$VOLUME_DIR"
cp -R "build/ApuntesMD.app" "$VOLUME_DIR/ApuntesMD.app"
ln -s /Applications "$VOLUME_DIR/Aplicaciones"
cp "MANUAL_DE_USUARIO.md" "$VOLUME_DIR/MANUAL_DE_USUARIO.md"
cp "LICENSE" "$VOLUME_DIR/LICENSE"
cp "Resources/BootstrapIcons-LICENSE.txt" "$VOLUME_DIR/BootstrapIcons-LICENSE.txt"

rm -f "$DMG_PATH"
hdiutil create \
  -volname "ApuntesMD ${VERSION}" \
  -srcfolder "$VOLUME_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH" >/dev/null

echo "==> DMG listo: $DMG_PATH"
