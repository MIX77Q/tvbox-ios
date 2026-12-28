#!/bin/sh
# 下载 Python-Apple-support 的 iOS 支持包并解压出 Python.xcframework 到 ios/Vendor/。
# 用法：在 ios/ 目录下执行  sh scripts/fetch_python_xcframework.sh
set -e
VERSION="3.13-b20"
URL="https://github.com/beeware/Python-Apple-support/releases/download/${VERSION}/Python-3.13-iOS-support.b20.tar.gz"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
mkdir -p "$ROOT/Vendor"
if [ -d "$ROOT/Vendor/Python.xcframework" ]; then
  echo "Vendor/Python.xcframework 已存在，跳过下载"
  exit 0
fi
TMP="$(mktemp -d)"
echo "下载 $URL"
curl -fL --retry 3 -o "$TMP/support.tar.gz" "$URL"
tar -xzf "$TMP/support.tar.gz" -C "$ROOT/Vendor" Python.xcframework
rm -rf "$TMP"
echo "完成：$ROOT/Vendor/Python.xcframework"
