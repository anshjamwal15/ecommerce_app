#!/usr/bin/env bash
#
# Production release APKs for ecommerce_app (from monorepo: apps/ecommerce_app).
#
# Size-oriented defaults:
#   --split-per-abi     Smaller APKs per architecture (recommended vs one fat APK).
#   --obfuscate         Shrinks Dart AOT artifacts; paired with split-debug-info.
#   --split-debug-info  Writes symbol maps under build/app/outputs/symbols (keep for
#                       deobfuscation; do not publish these files publicly if sensitive).
#
# Usage:
#   cd apps/ecommerce_app
#   ./scripts/build_prod_apk.sh
#
# Optional environment:
#   CLEAN=1                Run `flutter clean` before building.
#   SYMBOLS_DIR=path       Override split-debug-info output directory (default below).
#
# Outputs:
#   build/app/outputs/flutter-apk/app-*-release.apk
#

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

SYMBOLS_DIR="${SYMBOLS_DIR:-${ROOT}/build/app/outputs/symbols}"

if [[ "${CLEAN:-0}" == "1" ]]; then
  echo ">> flutter clean (CLEAN=1)"
  flutter clean
fi

echo ">> flutter pub get"
flutter pub get

echo ">> mkdir -p symbols: ${SYMBOLS_DIR}"
mkdir -p "${SYMBOLS_DIR}"

echo ">> flutter build apk --release --split-per-abi --obfuscate --split-debug-info=..."
flutter build apk --release \
  --split-per-abi \
  --obfuscate \
  --split-debug-info="${SYMBOLS_DIR}"

OUT_DIR="${ROOT}/build/app/outputs/flutter-apk"
echo ""
echo ">> Release APKs:"
if compgen -G "${OUT_DIR}"/app-*-release.apk > /dev/null 2>&1; then
  ls -lh "${OUT_DIR}"/app-*-release.apk
else
  echo "No release APK files matching app-*-release.apk under ${OUT_DIR}"
  exit 1
fi

echo ""
echo ">> Dart symbol maps: ${SYMBOLS_DIR}"
echo "   For Play Store uploads, consider: flutter build appbundle --release --obfuscate --split-debug-info=..."
