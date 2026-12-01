#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

echo "==> Building frontend (app) and Electron host..."
npm run build

echo "==> Building Go language_server for macOS..."
mkdir -p ls-src/bin
(cd ls-src && go build -o bin/language_server ./cmd/language_server)

ARCH="$(uname -m)"
if [ "$ARCH" = "arm64" ]; then
  EB_ARCH="--arm64"
else
  EB_ARCH="--x64"
fi

echo "==> Packaging Gravity.app ($ARCH)..."
npx --yes electron-builder --config electron-builder.mac.yml --mac "$EB_ARCH" -c.electronVersion=35.0.0

echo "==> Done! App bundle is in dist-release/mac-${ARCH}/Gravity.app"
