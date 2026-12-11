#!/bin/zsh
#
# Azimuth 배포본 빌드: archive → Developer ID export → 공증(notarize) → staple → DMG
#
# 결과물: dist/Azimuth-<version>.dmg  (드래그-투-Applications, Gatekeeper 통과)
#
# 정공법: Developer ID Application 인증서로 정상 서명 + Hardened Runtime + Apple 공증.
# (Apple Development/ad-hoc 서명은 배포 불가 — 공증이 거부된다.)
#
# ── 필요한 환경변수 ───────────────────────────────────────────────────────────
#   DEVELOPMENT_TEAM        Apple Developer Team ID (예: 7K6MK3KP9K)               [필수]
#   DEVELOPER_ID_IDENTITY   codesign 인증서 이름. 기본 "Developer ID Application"   [선택]
#
#   공증 자격은 아래 둘 중 하나:
#   (A) NOTARY_PROFILE      `xcrun notarytool store-credentials`로 저장한 키체인 프로필 이름
#   (B) APPLE_ID + APPLE_APP_PASSWORD(앱 암호) + DEVELOPMENT_TEAM
#
#   VERSION                 미지정 시 git 최신 태그(앞의 v 제거), 없으면 0.0.0-dev  [선택]
# ─────────────────────────────────────────────────────────────────────────────

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="Azimuth"
SCHEME="Azimuth"
PROJECT="$ROOT_DIR/Azimuth.xcodeproj"
BUILD_DIR="$ROOT_DIR/build"
DIST_DIR="$ROOT_DIR/dist"
ARCHIVE="$BUILD_DIR/$APP_NAME.xcarchive"
EXPORT_DIR="$BUILD_DIR/export"
APP="$EXPORT_DIR/$APP_NAME.app"
EXPORT_OPTS="$BUILD_DIR/ExportOptions.plist"

DEVELOPER_ID_IDENTITY="${DEVELOPER_ID_IDENTITY:-Developer ID Application}"

# ── 사전 점검 ────────────────────────────────────────────────────────────────
die() { print -u2 "release: $1"; exit 1; }

[[ -n "${DEVELOPMENT_TEAM:-}" ]] || die "DEVELOPMENT_TEAM 미설정 (Apple Team ID)"
if [[ -z "${NOTARY_PROFILE:-}" ]]; then
    [[ -n "${APPLE_ID:-}" && -n "${APPLE_APP_PASSWORD:-}" ]] \
        || die "공증 자격 없음: NOTARY_PROFILE 또는 (APPLE_ID + APPLE_APP_PASSWORD) 필요"
fi

# 버전 결정: 인자 > VERSION > git 태그 > 기본값
VERSION="${1:-${VERSION:-}}"
if [[ -z "$VERSION" ]]; then
    VERSION="$(git describe --tags --abbrev=0 2>/dev/null || echo "0.0.0-dev")"
fi
VERSION="${VERSION#v}"  # 앞의 v 제거
# 형식 방어: SemVer만 허용. CI에서 VERSION은 git 태그(github.ref_name)에서 오는데, 태그명에
# 셸/경로/XML 특수문자가 들어가면 DMG 경로·ExportOptions.plist를 오염시킬 수 있다(모든 사용처는
# 인용돼 인젝션은 불가하나, 방어적으로 형식을 강제한다).
[[ "$VERSION" =~ '^[0-9]+\.[0-9]+\.[0-9]+([-.][0-9A-Za-z.-]+)?$' ]] \
    || die "예상치 못한 VERSION 거부: '$VERSION' (SemVer X.Y.Z 형식만 허용)"
DMG="$DIST_DIR/$APP_NAME-$VERSION.dmg"

# CFBundleVersion(=CURRENT_PROJECT_VERSION)은 Sparkle이 "더 최신인가"를 비교하는 값이라
# 반드시 단조 증가해야 한다. SemVer 문자열($VERSION)을 그대로 쓰면 -rc/-dev 태그서 비교가
# 꼬일 수 있으므로, git 커밋 수(단조 증가 정수)를 빌드번호로 쓴다. 표시용 MARKETING_VERSION은
# 태그의 SemVer를 유지(CFBundleShortVersionString). CI 체크아웃은 fetch-depth: 0이어야 정확.
BUILD_NUMBER="$(git rev-list --count HEAD 2>/dev/null || echo 1)"

print "▸ Azimuth $VERSION (build $BUILD_NUMBER) 배포본 빌드 (team=$DEVELOPMENT_TEAM, id='$DEVELOPER_ID_IDENTITY')"

rm -rf "$BUILD_DIR" "$DIST_DIR"
mkdir -p "$BUILD_DIR" "$DIST_DIR"

# xcodebuild 출력은 파일로 받는다. 성공하면 끝 세 줄만, 실패하면 오류 줄(앞뒤 문맥 포함)과 끝 40줄을 보이고 멈춘다.
# 끝 세 줄만 보이던 때는 v2.1.0의 컴파일 실패가 "실패했다"는 요약만 남기고 오류 문장을 잃었다.
run_xcodebuild() {
    local log="$1"; shift
    if xcodebuild "$@" > "$log" 2>&1; then
        tail -3 "$log"
        return
    fi
    print -u2 "release: xcodebuild 실패. 오류 줄($log):"
    grep -n -B 2 -A 12 -E "error:|Stack dump:" "$log" | head -n 200 >&2 || true
    print -u2 "release: 로그 끝 40줄:"
    tail -40 "$log" >&2
    exit 1
}

# ── 1) Archive (Release + Hardened Runtime, Developer ID 서명) ────────────────
print "▸ [1/6] archive…"
run_xcodebuild "$BUILD_DIR/archive.log" archive \
    -project "$PROJECT" \
    -scheme "$SCHEME" \
    -configuration Release \
    -destination "generic/platform=macOS" \
    -archivePath "$ARCHIVE" \
    DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" \
    MARKETING_VERSION="$VERSION" \
    CURRENT_PROJECT_VERSION="$BUILD_NUMBER" \
    CODE_SIGN_STYLE=Manual \
    CODE_SIGN_IDENTITY="$DEVELOPER_ID_IDENTITY" \
    ENABLE_HARDENED_RUNTIME=YES \
    OTHER_CODE_SIGN_FLAGS="--timestamp"

# ── 2) ExportOptions.plist (developer-id) ────────────────────────────────────
cat > "$EXPORT_OPTS" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key><string>developer-id</string>
    <key>teamID</key><string>$DEVELOPMENT_TEAM</string>
    <key>signingStyle</key><string>manual</string>
    <key>signingCertificate</key><string>$DEVELOPER_ID_IDENTITY</string>
    <key>destination</key><string>export</string>
</dict>
</plist>
PLIST

# ── 3) Export (서명된 .app) ──────────────────────────────────────────────────
print "▸ [2/6] export (Developer ID)…"
run_xcodebuild "$BUILD_DIR/export.log" -exportArchive \
    -archivePath "$ARCHIVE" \
    -exportPath "$EXPORT_DIR" \
    -exportOptionsPlist "$EXPORT_OPTS"
[[ -d "$APP" ]] || die "export 실패: $APP 없음"

# ── 4) 서명/Hardened Runtime 검증 ────────────────────────────────────────────
print "▸ [3/6] 서명 검증…"
codesign --verify --deep --strict --verbose=2 "$APP"
codesign -dvvv "$APP" 2>&1 | grep -iE "^Authority=Developer ID|runtime" || \
    die "Developer ID/Hardened Runtime 확인 실패 — 인증서를 점검하라"

# ── 5) 공증 (notarytool) + staple ────────────────────────────────────────────
print "▸ [4/6] 공증 제출 (수 분 소요)…"
ZIP="$BUILD_DIR/$APP_NAME.zip"
ditto -c -k --keepParent "$APP" "$ZIP"
if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$ZIP" --keychain-profile "$NOTARY_PROFILE" --wait
else
    xcrun notarytool submit "$ZIP" \
        --apple-id "$APPLE_ID" \
        --password "$APPLE_APP_PASSWORD" \
        --team-id "$DEVELOPMENT_TEAM" \
        --wait
fi
print "▸ [5/6] staple…"
xcrun stapler staple "$APP"

# ── 6) DMG (드래그-투-Applications) ──────────────────────────────────────────
print "▸ [6/6] DMG 생성…"
STAGE="$BUILD_DIR/dmg-stage"
rm -rf "$STAGE"; mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/"

# 앱 아이콘(Icon Composer `AppIcon.icon`)으로 DMG 볼륨 아이콘(.icns) 생성 → create-dmg --volicon에 사용.
# 빌드된 앱의 AppIcon.icns는 macOS 14–15용 대체본이라 256px까지만 있다. 선택된 Xcode의 ictool로 크기별 PNG를 뽑고,
# ictool이 없으면(Icon Composer 없는 Xcode) 그 대체본을 쓴다.
ICONSET="$BUILD_DIR/$APP_NAME.iconset"
VOLICON="$BUILD_DIR/$APP_NAME.icns"
ICTOOL="$(xcode-select -p)/../Applications/Icon Composer.app/Contents/Executables/ictool"
if [[ -x "$ICTOOL" ]]; then
  rm -rf "$ICONSET"; mkdir -p "$ICONSET"
  for size in 16 32 128 256 512; do
    for scale in 1 2; do
      suffix=""; [[ $scale == 2 ]] && suffix="@2x"
      "$ICTOOL" "$ROOT_DIR/$APP_NAME/AppIcon.icon" --export-image --output-file "$ICONSET/icon_${size}x${size}${suffix}.png" \
        --platform macOS --rendition Default --width $size --height $size --scale $scale > /dev/null
    done
  done
  iconutil -c icns "$ICONSET" -o "$VOLICON"
else
  print "  ictool 없음 → 빌드된 앱의 AppIcon.icns를 볼륨 아이콘으로 사용"
  cp "$APP/Contents/Resources/AppIcon.icns" "$VOLICON"
fi

# DMG 창 배경(구름 낀 하늘 + 앱 아이콘 뒤 방위계 + Applications로 가는 점선 항로와 비행기, #179). 좌표는 540×380, 아이콘 100.
# 배경 PNG는 scripts/dmg/make-background.swift가 그린다(배치·색을 바꾸면 다시 실행).
# Retina 선명도: 1x+2x PNG를 hidpi multi-rep TIFF로 결합해 Finder가 화면 배율에
# 맞는 rep을 고르게 한다(create-dmg 1.2.3은 @2x 파일을 자동 인식하지 않으므로
# 단일 TIFF로 넘긴다). tiffutil은 Command Line Tools에 포함.
BG_SRC="$ROOT_DIR/scripts/dmg"
BG="$BUILD_DIR/background.tiff"
tiffutil -cathidpicheck "$BG_SRC/background.png" "$BG_SRC/background@2x.png" -out "$BG" >/dev/null

if command -v create-dmg >/dev/null 2>&1; then
    # create-dmg는 성공해도 종료코드가 비정상일 때가 있어 가드한다.
    create-dmg \
        --volname "$APP_NAME" \
        --volicon "$VOLICON" \
        --background "$BG" \
        --window-size 540 380 \
        --icon-size 100 \
        --icon "$APP_NAME.app" 140 200 \
        --hide-extension "$APP_NAME.app" \
        --app-drop-link 400 200 \
        --no-internet-enable \
        "$DMG" "$STAGE" || true
fi
if [[ ! -f "$DMG" ]]; then
    print "  (create-dmg 미사용/실패 → hdiutil 폴백)"
    ln -s /Applications "$STAGE/Applications"
    hdiutil create -volname "$APP_NAME" -srcfolder "$STAGE" -ov -format UDZO "$DMG"
fi

# DMG 컨테이너도 Developer ID 서명 → 공증 → staple(다운로드 시 경고 0, spctl open 통과).
# 앱은 이미 공증·staple됐지만, 배포 산출물인 DMG 자체에도 서명+티켓을 박는다(정석 순서).
print "▸ [+] DMG 서명 + 공증 + staple…"
codesign --force --timestamp --sign "$DEVELOPER_ID_IDENTITY" "$DMG"
if [[ -n "${NOTARY_PROFILE:-}" ]]; then
    xcrun notarytool submit "$DMG" --keychain-profile "$NOTARY_PROFILE" --wait
else
    xcrun notarytool submit "$DMG" \
        --apple-id "$APPLE_ID" \
        --password "$APPLE_APP_PASSWORD" \
        --team-id "$DEVELOPMENT_TEAM" \
        --wait
fi
xcrun stapler staple "$DMG"

print "✅ 완료: $DMG"
ls -la "$DMG" | cat
