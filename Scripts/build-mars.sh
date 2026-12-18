#!/usr/bin/env bash
set -euo pipefail

vendor="$(cd "$(dirname "$0")/../Vendor/Mars" && pwd)"
work="$(mktemp -d "${TMPDIR:-/tmp}/logkit-mars.XXXXXXXX")"
trap 'rm -rf "$work"' EXIT
output="${1:-$vendor/mars.xcframework.zip}"
[[ "$output" = /* ]] || output="$PWD/$output"
base=6aa5b567afada93936252bac2f271c4b43eccd1f

git -C "$work" init -q
git -C "$work" fetch -q --depth=1 https://github.com/Tencent/mars.git "$base"
git -C "$work" checkout -q --detach FETCH_HEAD
git -C "$work" -c user.name=LogKit -c user.email=build@localhost am \
    --committer-date-is-author-date "$vendor"/Patches/*.patch

cd "$work/mars"
TZ=Asia/Shanghai xlog/tests/run_formatter_tests.sh
python3 xlog/tests/verify_ios_xcframework_unittest.py
python3 build_ios.py --xlog-xcframework
framework=cmake_build/iOS-xlog-xcframework/mars.xcframework
# Xcode 为静态 framework 注入宿主版本的占位 dylib，改为直接交付与 plist 匹配的 xlog 动态库。
for bundle in "$framework"/*/mars.framework; do
    sdk=iphoneos
    suffix=
    if [[ "$bundle" == *-simulator/* ]]; then
        sdk=iphonesimulator
        suffix=-simulator
        # arm64 模拟器最低支持 iOS 14，两个架构共用一份 plist。
        plutil -replace MinimumOSVersion -string 14.0 "$bundle/Info.plist"
    fi
    minimum=$(plutil -extract MinimumOSVersion raw "$bundle/Info.plist")
    archive="$bundle/mars"
    architectures=$(xcrun lipo -archs "$archive")
    slices=()
    for arch in $architectures; do
        if [[ "$architectures" == "$arch" ]]; then
            cp "$archive" "$work/libmars.a"
        else
            xcrun lipo "$archive" -thin "$arch" -output "$work/libmars.a"
        fi
        (
            cd "$work"
            # 只链接 xlog 入口及其依赖，完整归档还包含未使用的网络模块。
            xcrun ar -x libmars.a appender.cc.o xlogger.cc.o xloggerbase.c.o \
                xlogger_category.cc.o xlogger_interface.cc.o xlogger_threadinfo.mm.o
            xcrun --sdk "$sdk" clang++ -dynamiclib -target "$arch-apple-ios$minimum$suffix" \
                -isysroot "$(xcrun --sdk "$sdk" --show-sdk-path)" -install_name @rpath/mars.framework/mars \
                appender.cc.o xlogger*.o libmars.a -framework Foundation -framework CoreTelephony \
                -framework SystemConfiguration -lz -lresolv -o "mars-$arch"
        )
        slices+=("$work/mars-$arch")
    done
    xcrun lipo -create "${slices[@]}" -output "$archive"
done
python3 xlog/tests/verify_ios_xcframework.py "$framework"
(cd "$(dirname "$framework")" && zip -q -X -r "$work/mars.xcframework.zip" mars.xcframework)
mkdir -p "$(dirname "$output")"
cp "$work/mars.xcframework.zip" "$output"
