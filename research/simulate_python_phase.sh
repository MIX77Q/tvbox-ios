#!/bin/sh
# 在非 macOS 机器上验证 ios/scripts/install_python_runtime.sh 的目录逻辑。
#
# 做法：
#   1) 下载（或复用）Python-Apple-support 支持包，取 lib + 两个切片；
#   2) 造一个假的 SRCROOT 与假的 App bundle 路径；
#   3) 用 PATH 里的 rsync / plutil 替身（本脚本生成）执行真实的构建脚本；
#   4) 断言：lib-dynload 的 .so 全部转成 Frameworks/*.framework（.fwork/.origin 齐全），
#      公共标准库与切片专有文件合并、site-packages 就位。
#
# 用法：
#   sh research/simulate_python_phase.sh                    # 自动下载支持包
#   PYIOS_TARBALL=/path/pyios.tar.gz sh research/simulate_python_phase.sh   # 复用本地包
#
# 注意：只验证脚本的目录/文件处理逻辑，不验证 Mach-O 二进制本身与 codesign（这两步只在 macOS 上跑）。
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
IOS_DIR="$(cd "$HERE/../ios" && pwd)"
WORK="${TMPDIR:-/tmp}/tvbox-pysim"
# Git Bash 的 TMPDIR 可能是 `C://...` 形式，统一成 POSIX 路径，避免 rm/参数转义踩坑
if command -v cygpath >/dev/null 2>&1; then WORK="$(cygpath -u "$WORK")"; fi
rm -rf "$WORK"
mkdir -p "$WORK/stub" "$WORK/src/Vendor" "$WORK/src/TVBox/Resources"

TARBALL="${PYIOS_TARBALL:-}"
if [ -z "$TARBALL" ]; then
  TARBALL="$WORK/pyios.tar.gz"
  echo "下载 Python-Apple-support 3.13-b20 …"
  curl -fsL --retry 3 -o "$TARBALL" \
    "https://github.com/beeware/Python-Apple-support/releases/download/3.13-b20/Python-3.13-iOS-support.b20.tar.gz"
fi
[ -f "$TARBALL" ] || { echo "找不到支持包：$TARBALL"; exit 1; }

echo "解压标准库与切片（模拟器 + 设备）…"
tar -xzf "$TARBALL" -C "$WORK/src/Vendor" \
  Python.xcframework/lib \
  Python.xcframework/ios-arm64_x86_64-simulator \
  Python.xcframework/ios-arm64 \
  Python.xcframework/build \
  Python.xcframework/Info.plist
cp -R "$IOS_DIR/TVBox/Resources/python" "$WORK/src/TVBox/Resources/python"

# ---- rsync / plutil 替身 ----
cat > "$WORK/stub/rsync" <<'PYEOF'
#!/usr/bin/env python3
"""极简 rsync 替身：只模拟 -a / -u / --delete / --exclude。"""
import sys, os, shutil, fnmatch

args = sys.argv[1:]
delete, excludes, paths = False, [], []
i = 0
while i < len(args):
    a = args[i]
    if a == "--delete":
        delete = True
    elif a == "--exclude":
        excludes.append(args[i + 1]); i += 1
    elif a.startswith("-"):
        pass
    else:
        paths.append(a)
    i += 1
if len(paths) < 2:
    sys.stderr.write("stub rsync: need src and dst\n"); sys.exit(1)
src, dst = paths[0], paths[1]

def excluded(name):
    return any(fnmatch.fnmatch(name, pat) for pat in excludes)

if not (src.endswith("/") or os.path.isdir(src)):
    os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
    shutil.copy2(src, dst)
    sys.exit(0)

os.makedirs(dst, exist_ok=True)
if delete:
    for entry in list(os.listdir(dst)):
        if excluded(entry):
            continue
        if not os.path.exists(os.path.join(src, entry)) and not os.path.islink(os.path.join(src, entry)):
            full = os.path.join(dst, entry)
            shutil.rmtree(full) if os.path.isdir(full) and not os.path.islink(full) else os.remove(full)

def copy_tree(s, d):
    os.makedirs(d, exist_ok=True)
    for name in os.listdir(s):
        if excluded(name):
            continue
        sp, dp = os.path.join(s, name), os.path.join(d, name)
        if os.path.isdir(sp) and not os.path.islink(sp):
            copy_tree(sp, dp)
        elif os.path.islink(sp):
            if os.path.lexists(dp):
                os.remove(dp)
            os.symlink(os.readlink(sp), dp)
        else:
            shutil.copy2(sp, dp)

for name in os.listdir(src):
    if excluded(name):
        continue
    sp, dp = os.path.join(src, name), os.path.join(dst, name)
    if os.path.isdir(sp) and not os.path.islink(sp):
        copy_tree(sp, dp)
    else:
        shutil.copy2(sp, dp)
PYEOF
cat > "$WORK/stub/plutil" <<'PYEOF'
#!/usr/bin/env python3
"""极简 plutil 替身：只支持 -replace KEY -string VALUE plist。"""
import sys, plistlib
a = sys.argv[1:]
if len(a) >= 5 and a[0] == "-replace" and a[2] == "-string":
    with open(a[4], "rb") as fh:
        data = plistlib.load(fh)
    data[a[1]] = a[3]
    with open(a[4], "wb") as fh:
        plistlib.dump(data, fh)
    sys.exit(0)
sys.stderr.write("stub plutil: unsupported args %r\n" % (a,))
sys.exit(1)
PYEOF
chmod +x "$WORK/stub/rsync" "$WORK/stub/plutil"

run_case() {
  label="$1"; platform="$2"; archs="$3"; bundle="$4"
  rm -rf "$bundle"
  PATH="$WORK/stub:$PATH" \
  SRCROOT="$WORK/src" \
  CODESIGNING_FOLDER_PATH="$bundle" \
  EFFECTIVE_PLATFORM_NAME="$platform" \
  ARCHS="$archs" \
  PRODUCT_BUNDLE_IDENTIFIER="com.example.tvbox" \
  CODE_SIGNING_ALLOWED="NO" \
  EXPANDED_CODE_SIGN_IDENTITY="" \
  sh "$IOS_DIR/scripts/install_python_runtime.sh" > "$WORK/$label.log" 2>&1 || { echo "[$label] 脚本失败："; cat "$WORK/$label.log"; exit 1; }

  frameworks=$(ls "$bundle/Frameworks" 2>/dev/null | wc -l | tr -d ' ')
  so_left=$(ls "$bundle/python/lib/python3.13/lib-dynload"/*.so 2>/dev/null | wc -l | tr -d ' ')
  fwork=$(ls "$bundle/python/lib/python3.13/lib-dynload"/*.fwork 2>/dev/null | wc -l | tr -d ' ')
  sites=$(ls "$bundle/python/lib/python3.13/site-packages" | wc -l | tr -d ' ')
  [ "$frameworks" = "68" ] && [ "$so_left" = "0" ] && [ "$fwork" = "68" ] && [ "$sites" -ge 20 ] || {
    echo "[$label] 断言失败：frameworks=$frameworks so_left=$so_left fwork=$fwork sites=$sites"; exit 1; }
  # 抽查一个 framework 的元数据与指针文件
  plist="$bundle/Frameworks/_heapq.framework/Info.plist"
  fw_exec=$(python3 -c "import plistlib,sys; print(plistlib.load(open(sys.argv[1],'rb'))['CFBundleExecutable'])" "$plist")
  fw_id=$(python3 -c "import plistlib,sys; print(plistlib.load(open(sys.argv[1],'rb'))['CFBundleIdentifier'])" "$plist")
  [ "$fw_exec" = "_heapq" ] && [ "$fw_id" = "com.example.tvbox.-heapq" ] || { echo "[$label] Info.plist 断言失败: $fw_exec / $fw_id"; exit 1; }
  [ "$(cat "$bundle/python/lib/python3.13/lib-dynload/_heapq".*.fwork)" = "Frameworks/_heapq.framework/_heapq" ] || { echo "[$label] .fwork 内容不对"; exit 1; }
  echo "[$label] OK  frameworks=$frameworks fwork=$fwork so_left=$so_left site-entries=$sites"
}

run_case "sim-arm64+x86_64" "-iphonesimulator" "arm64 x86_64" "$WORK/out-sim/TVBox.app"
run_case "sim-arm64-rerun"  "-iphonesimulator" "arm64"          "$WORK/out-sim/TVBox.app"
run_case "device-arm64"      "-iphoneos"        "arm64"          "$WORK/out-device/TVBox.app"
echo "全部通过（工作目录：$WORK）"
