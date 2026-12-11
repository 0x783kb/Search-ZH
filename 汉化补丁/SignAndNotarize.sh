#!/bin/bash
# Search-ZH 开发者账号签名 + Apple 公证脚本
#
# 作用：把 ad-hoc 签名的 Search-ZH.app 换成 Developer ID 签名并公证，
#       让用户从 GitHub 下载后双击即可打开，不再需要"右键 → 打开"。
#
# 前置条件（一次性）：
#   1. 加入 Apple Developer Program（个人账号即可，约 ¥688/年）
#   2. 在 developer.apple.com 创建 "Developer ID Application" 证书，
#      下载 .cer 并双击安装到"钥匙串访问"（ login 钥匙串）
#   3. 在 appleid.apple.com → 安全，生成"App 专用密码"（不是 Apple ID 登录密码）
#   4. 保存公证凭据到钥匙串（只需一次）：
#        xcrun notarytool store-credentials searchzh \
#          --apple-id "你的AppleID" \
#          --team-id "你的TeamID" \
#          --password "你的App专用密码"
#      Team ID 在 developer.apple.com 右上角 Membership 里可见。
#
# 用法：
#   cd /Users/jackma/WorkBuddy/2026-12-11-10-56-53
#   bash 汉化补丁/SignAndNotarize.sh
#
# 可选环境变量：
#   SEARCH_SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)"  # 多证书时指定
#   SEARCH_NOTARY_PROFILE=searchzh                                      # 公证凭据名
#
# 注意：不要用上游的 ./build.sh release ship —— 它会把 bundle id 改回
#       com.officecommun.search，且可能带入原作者的受限权限，签名会失败。
#       本脚本使用项目自带的 Search.entitlements（只含相机/麦克风/定位/通讯录
#       四个普通权限，无 team-id、无 iCloud、无 passkey），适配你自己的账号。

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/Search/Search-ZH.app"
ENTITLEMENTS="$ROOT/Search/Search.entitlements"
IDENT="com.searchzh.app"
NOTARY_PROFILE="${SEARCH_NOTARY_PROFILE:-searchzh}"
FINAL_ZIP="$ROOT/Search/Search-ZH_v1.0.zip"
SUBMIT_ZIP="$ROOT/Search-ZH.notarize.zip"

if [ ! -d "$APP" ]; then
  echo "找不到 $APP" >&2
  exit 1
fi

echo "==> 1/7 列出本机签名身份"
security find-identity -v -p codesigning || true

SIGN_IDENTITY="${SEARCH_SIGN_IDENTITY:-}"
if [ -z "$SIGN_IDENTITY" ]; then
  SIGN_IDENTITY="$(security find-identity -v -p codesigning 2>/dev/null \
    | grep 'Developer ID Application:' | head -1 \
    | sed -E 's/^[[:space:]]*[0-9]+\)[^"]*"([^"]+)".*/\1/')"
fi
if [ -z "$SIGN_IDENTITY" ]; then
  echo "未找到 Developer ID Application 证书，请先安装证书到钥匙串。" >&2
  exit 1
fi
echo "使用签名身份: $SIGN_IDENTITY"

echo "==> 2/7 Developer ID 签名（Hardened Runtime）"
codesign --force --deep --timestamp --options runtime \
  --identifier "$IDENT" \
  --entitlements "$ENTITLEMENTS" \
  --sign "$SIGN_IDENTITY" "$APP"

echo "==> 3/7 验证签名"
codesign --verify --deep --strict "$APP"
codesign -dvv "$APP" 2>&1 | grep -E 'Identifier=|TeamIdentifier=|Authority=' || true

echo "==> 4/7 打包提交公证用的 zip"
rm -f "$SUBMIT_ZIP"
ditto -c -k --keepParent "$APP" "$SUBMIT_ZIP"

echo "==> 5/7 提交 Apple 公证（等待结果，通常几分钟）"
xcrun notarytool submit "$SUBMIT_ZIP" \
  --keychain-profile "$NOTARY_PROFILE" --wait

echo "==> 6/7 staple 公证票据到 App"
xcrun stapler staple "$APP"
xcrun stapler validate "$APP"
echo "--- Gatekeeper 模拟评估（应显示 accepted）---"
spctl -a -vv -t install "$APP"

echo "==> 7/7 重新打最终分发 zip 并给出校验值"
rm -f "$FINAL_ZIP"
ditto -c -k --keepParent "$APP" "$FINAL_ZIP"
shasum -a 256 "$FINAL_ZIP"

echo "完成。最终包：$FINAL_ZIP"
echo "可删除中间文件：rm -f \"$SUBMIT_ZIP\""
