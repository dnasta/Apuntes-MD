#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

echo "==> Generando proyecto con XcodeGen"
xcodegen generate >/dev/null

echo "==> Compilando"
DERIVED="${TMPDIR:-/tmp}/ApuntesMDDerived"
LOG="${TMPDIR:-/tmp}/ApuntesMDBuild.log"

if ! xcodebuild \
  -project ApuntesMD.xcodeproj \
  -scheme ApuntesMD \
  -configuration Debug \
  -derivedDataPath "$DERIVED" \
  build > "$LOG" 2>&1; then
  echo "La compilación falló:" >&2
  grep -E "error:|BUILD FAILED" "$LOG" | sort -u >&2 || tail -40 "$LOG" >&2
  exit 1
fi

grep -E "warning: .*\.swift" "$LOG" | sort -u || true

APP="$DERIVED/Build/Products/Debug/ApuntesMD.app"
if [ ! -d "$APP" ]; then
  echo "No se encontró la app compilada en $APP" >&2
  exit 1
fi

mkdir -p build
rm -rf "build/ApuntesMD.app"
cp -R "$APP" "build/ApuntesMD.app"
echo "==> Listo: build/ApuntesMD.app"
