#!/bin/sh
# Downloads the on-device voice engine (sherpa-onnx + ONNX Runtime) into Vendor/.
# The binaries are too large for git, so run this once after cloning, before building.
# sherpa-onnx 2.x no longer includes eSpeak NG, which keeps the engine free of GPL code.
set -eu

VERSION="2.0.4"
ORT_VERSION="1.28.2"
SHERPA_URL="https://github.com/k2-fsa/sherpa-onnx/releases/download/xcframework/sherpa-onnx-v$VERSION-ios-static.xcframework.zip"
SHERPA_SHA="4a4e58ea56acfb240003cb2fcf15c88117b3afbc75e779ab7fa12c7a005c8979"
ORT_URL="https://github.com/csukuangfj/onnxruntime-libs/releases/download/v$ORT_VERSION/onnxruntime-ios-static-xcframework-$ORT_VERSION.xcframework.zip"
ORT_SHA="2c2299acbb461d26d4bac4bc85985d40e7c7177ed6072703ae0846d88b0b4599"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VENDOR="$ROOT/Vendor"

if [ -d "$VENDOR/sherpa-onnx.xcframework/ios-arm64/SherpaOnnxC.framework" ] && [ -d "$VENDOR/onnxruntime.xcframework" ]; then
  echo "Voice engine already in $VENDOR"
  exit 0
fi

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

fetch() {
  curl -fL --progress-bar -o "$TMP/$1" "$2"
  echo "$3  $TMP/$1" | shasum -a 256 -c -
  unzip -q "$TMP/$1" -d "$TMP"
}

echo "Downloading sherpa-onnx $VERSION for iOS…"
fetch sherpa.zip "$SHERPA_URL" "$SHERPA_SHA"
echo "Downloading ONNX Runtime $ORT_VERSION for iOS…"
fetch ort.zip "$ORT_URL" "$ORT_SHA"

mkdir -p "$VENDOR"
rm -rf "$VENDOR/sherpa-onnx.xcframework" "$VENDOR/onnxruntime.xcframework"
mv "$TMP/sherpa-onnx.xcframework" "$VENDOR/"
mv "$TMP/onnxruntime.xcframework" "$VENDOR/"

echo "Voice engine ready in $VENDOR"
