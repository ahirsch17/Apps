#!/bin/sh
# Downloads the on-device voice engine (sherpa-onnx + ONNX Runtime) into Vendor/.
# The binaries are too large for git, so run this once after cloning, before building.
set -eu

VERSION="1.13.4"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VENDOR="$ROOT/Vendor"

if [ -d "$VENDOR/sherpa-onnx.xcframework" ] && [ -d "$VENDOR/onnxruntime.xcframework" ]; then
  echo "Voice engine already in $VENDOR"
  exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading sherpa-onnx $VERSION for iOS…"
curl -fL --progress-bar -o "$TMP/ios.tar.bz2" \
  "https://github.com/k2-fsa/sherpa-onnx/releases/download/v$VERSION/sherpa-onnx-v$VERSION-ios.tar.bz2"
tar xjf "$TMP/ios.tar.bz2" -C "$TMP"

mkdir -p "$VENDOR"
rm -rf "$VENDOR/sherpa-onnx.xcframework" "$VENDOR/onnxruntime.xcframework"
cp -R "$TMP/build-ios/sherpa-onnx.xcframework" "$VENDOR/"
# The release ships onnxruntime behind a versioned symlink. Copy the real folder.
cp -RL "$TMP/build-ios/ios-onnxruntime/onnxruntime.xcframework" "$VENDOR/"

echo "Voice engine ready in $VENDOR"
