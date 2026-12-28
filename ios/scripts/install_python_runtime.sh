#!/bin/sh
# Xcode 构建脚本：把 Python 标准库、扩展模块与纯 Python 依赖安装进 App bundle。
# 逻辑参考 Python-Apple-support 的 build/utils.sh：
#   1) 拷入 lib/python3.13 与对应架构的 lib-dynload
#   2) 把 lib-dynload/*.so 改造成 Frameworks/*.framework（iOS 只允许从 Frameworks 加载代码）
#   3) 把 Resources/python（tvbox_bridge / base / Crypto / cryptography / requests / bs4 …）放进 site-packages
set -e

XCF="$SRCROOT/Vendor/Python.xcframework"
if [ ! -d "$XCF" ]; then
  echo "note: 未找到 $XCF，跳过 Python 运行时安装（App 内 Python 站点将不可用）"
  exit 0
fi

DEST="$CODESIGNING_FOLDER_PATH/python"
LIB="$DEST/lib"

case "$EFFECTIVE_PLATFORM_NAME" in
  -iphonesimulator)
    if [ -d "$XCF/ios-arm64_x86_64-simulator" ]; then SLICE="ios-arm64_x86_64-simulator"; else SLICE="ios-arm64-simulator"; fi
    ;;
  -iphoneos) SLICE="ios-arm64" ;;
  *) SLICE="ios-arm64" ;;
esac

mkdir -p "$LIB"
# 公共标准库 + 平台相关文件（_sysconfigdata、os.py 等）
rsync -a --delete "$XCF/lib/" "$LIB/" --exclude 'libpython*.dylib'
for arch in $ARCHS; do
  if [ -d "$XCF/$SLICE/lib-$arch" ]; then
    rsync -a "$XCF/$SLICE/lib-$arch/" "$LIB/" --exclude 'libpython*.dylib'
  fi
done

PY_DIR="$(ls -1 "$LIB" | grep -E '^python3\.[0-9]+$' | head -1)"
if [ -z "$PY_DIR" ]; then
  echo "error: 没有在 $LIB 下找到 python3.x 目录"
  exit 1
fi
DYLIB_DIR="$LIB/$PY_DIR/lib-dynload"

# 把 .so 扩展模块转换成 framework
if [ -d "$DYLIB_DIR" ]; then
  find "$DYLIB_DIR" -name '*.so' | while IFS= read -r SO; do
    NAME="$(basename "$SO")"
    MOD="${NAME%%.*}"
    FW_DIR="$CODESIGNING_FOLDER_PATH/Frameworks/$MOD.framework"
    # 与官方 install_dylib 一致：模块名里的下划线在 bundle id 中替换成连字符
    BUNDLE_ID="$(printf '%s.%s' "$PRODUCT_BUNDLE_IDENTIFIER" "$MOD" | tr '_' '-')"
    mkdir -p "$FW_DIR"
    if [ -f "$XCF/build/iOS-dylib-Info-template.plist" ]; then
      cp "$XCF/build/iOS-dylib-Info-template.plist" "$FW_DIR/Info.plist"
      plutil -replace CFBundleExecutable -string "$MOD" "$FW_DIR/Info.plist"
      plutil -replace CFBundleIdentifier -string "$BUNDLE_ID" "$FW_DIR/Info.plist"
    fi
    mv "$SO" "$FW_DIR/$MOD"
    REL="${SO#"$CODESIGNING_FOLDER_PATH"/}"
    printf '%s\n' "Frameworks/$MOD.framework/$MOD" > "${SO%.so}.fwork"
    printf '%s\n' "${REL%.so}.fwork" > "$FW_DIR/$MOD.origin"
    if [ -n "$EXPANDED_CODE_SIGN_IDENTITY" ] && [ "$CODE_SIGNING_ALLOWED" != "NO" ]; then
      /usr/bin/codesign --force --sign "$EXPANDED_CODE_SIGN_IDENTITY" ${OTHER_CODE_SIGN_FLAGS:-} \
        -o runtime --timestamp=none --preserve-metadata=identifier,entitlements,flags --generate-entitlement-der "$FW_DIR" >/dev/null 2>&1 || true
    fi
  done
fi

# 纯 Python 应用代码与依赖
SITE="$LIB/$PY_DIR/site-packages"
mkdir -p "$SITE"
rsync -a "$SRCROOT/TVBox/Resources/python/" "$SITE/" --exclude '__pycache__' --exclude '*.pyc'
echo "Python runtime installed into $DEST ($PY_DIR)"
