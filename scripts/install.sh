#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

./scripts/build.sh

SOURCE_APP="build/ApuntesMD.app"
TARGET_APP="/Applications/ApuntesMD.app"
OLD_APP="/Applications/Notas de escritorio.app"
OLD_APPEX="$OLD_APP/Contents/PlugIns/NotasWidget.appex"

pkill -x "ApuntesMD" 2>/dev/null || true
pkill -x "Notas de escritorio" 2>/dev/null || true
# Terminar también el proceso de la extensión del widget para que el sistema
# cargue la versión recién instalada en lugar de seguir usando la anterior.
pkill -f "ApuntesMDWidget.appex/Contents/MacOS/ApuntesMDWidget" 2>/dev/null || true
pkill -f "NotasWidget.appex/Contents/MacOS/NotasWidget" 2>/dev/null || true
sleep 1

# Desregistrar y quitar la app anterior si existía
if [ -d "$OLD_APP" ]; then
  pluginkit -r "$OLD_APPEX" 2>/dev/null || true
  rm -rf "$OLD_APP"
fi

rm -rf "$TARGET_APP"
cp -R "$SOURCE_APP" "$TARGET_APP"
codesign --verify --deep --strict "$TARGET_APP"

LSREG="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
"$LSREG" -f "$TARGET_APP"
pluginkit -a "$TARGET_APP/Contents/PlugIns/ApuntesMDWidget.appex" 2>/dev/null || true

echo "==> Instalada en $TARGET_APP"
echo "==> Widget registrado:"
pluginkit -m -p com.apple.widgetkit-extension 2>/dev/null | grep -i "apuntesmd" || echo "(ejecutá la app una vez y revisá de nuevo)"
