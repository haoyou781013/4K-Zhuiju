#!/usr/bin/env bash
# 4K-Zhuiju 本地构建（release 默认；传 debug 可出调试包）。
#
# 前置条件（已在本机配置好）：
# - Flutter SDK 带 android-arm64-release/linux-arm64/gen_snapshot → release 可出包
# - release 关闭符号表提取（debugSymbolLevel=none），否则会调 NDK 的 x86 llvm-objcopy
# - path_provider_android / shared_preferences_android 锁在无 jni 版本
set -euo pipefail
cd "$(dirname "$0")/.."

APP=code/flutter_app
MODE="${1:-release}"
export PATH=/opt/flutter/bin:$PATH
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
export JAVA_HOME=/usr/lib/jvm/java-17-openjdk-arm64
export ANDROID_HOME=/opt/android-sdk

if ! grep -q 'path_provider_android: 2\.2' "$APP/pubspec.yaml"; then
  echo "✗ pubspec 里 path_provider_android 未锁 2.2.x，会引入 jni native 构建"
  exit 1
fi

cd "$APP"
if [ "$MODE" = "debug" ]; then
  BUILD_ARGS="--debug"
  APK=build/app/outputs/flutter-apk/app-debug.apk
  OUT=4K-Zhuiju-debug.apk
else
  BUILD_ARGS="--release"
  APK=build/app/outputs/flutter-apk/app-release.apk
  OUT=4K-Zhuiju-release.apk
fi

echo "== build apk ($MODE, arm64) =="
flutter --no-version-check build apk "$BUILD_ARGS" --target-platform android-arm64

[ -f "$APK" ] || { echo "构建产物缺失: $APK"; exit 1; }
SIZE=$(stat -c %s "$APK")
mkdir -p ../../dist
cp "$APK" "../../dist/$OUT"
echo "产物: dist/$OUT ($((SIZE / 1048576)) MiB)"
sha256sum "../../dist/$OUT" | awk '{print "SHA256:", $1}'
