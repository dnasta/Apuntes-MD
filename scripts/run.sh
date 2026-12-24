#!/bin/bash
set -euo pipefail

cd "$(dirname "$0")/.."

TARGET_APP="/Applications/ApuntesMD.app"

if [ ! -d "$TARGET_APP" ]; then
  ./scripts/install.sh
fi

open "$TARGET_APP"
