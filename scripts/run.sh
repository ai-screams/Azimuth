#!/bin/zsh

# 권한(Accessibility 등)이 필요한 실행/테스트는 반드시 이 스크립트로 한다.
#
# `make build`(scripts/build.sh)는 CODE_SIGNING_ALLOWED=NO로 빌드해 ad-hoc(linker-signed)
# 산출물을 만든다. ad-hoc 서명은 빌드마다 cdhash가 바뀌어 designated requirement가 불안정하고,
# 그러면 TCC가 매번 "다른 앱"으로 보고 Accessibility 권한이 무효화된다(권한 꼬임).
#
# 이 스크립트는 안정적인 Apple Development 정체성으로 서명해 빌드한다. designated requirement가
# `identifier "com.aiscream.Azimuth.debug" + Apple Development 리프`에 고정되므로, 같은 서명으로
# 재빌드해도 한 번 부여한 권한이 유지된다. 이것이 정공법이다(권한 우회·검사 무력화 금지).
#
# Debug 번들 ID는 릴리스(com.aiscream.Azimuth)와 분리되어 있다 — /Applications 설치본과
# 개발 빌드가 같은 ID를 쓰면 TCC가 하나의 권한 항목(csreq)을 두고 충돌해 권한이 꼬인다.

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

# 머신/계정이 달라도 덮어쓸 수 있도록 환경변수로 재정의 가능. 기본값은 프로젝트의 개발팀.
DEVELOPMENT_TEAM="${DEVELOPMENT_TEAM:-7K6MK3KP9K}"

# 빌드 산출물 경로를 빌드 설정에서 직접 읽는다(하드코딩 금지). 빌드하지 않아도 읽히므로 빌드 전에 구한다.
# 1행 = .app 경로, 2행 = 그 안의 실행 파일 경로.
BUILD_PATHS=("${(@f)$(
    xcodebuild \
        -project "$ROOT_DIR/Azimuth.xcodeproj" \
        -scheme Azimuth \
        -configuration Debug \
        -showBuildSettings 2>/dev/null \
    | awk -F' = ' '
        / BUILT_PRODUCTS_DIR /{dir=$2}
        / FULL_PRODUCT_NAME /{name=$2}
        / EXECUTABLE_PATH /{exe=$2}
        END{print dir "/" name; print dir "/" exe}
    '
)}")
APP_PATH="${BUILD_PATHS[1]}"
APP_EXEC="${BUILD_PATHS[2]}"

# 실행 파일 경로가 정확히 $1인 프로세스의 pid. `ps -o comm=`은 실행 파일의 전체 경로를 준다.
# `pkill -f`(정규식)를 쓰지 않아 경로의 '.'이 아무 문자와 맞지 않고, 이 awk 자신의 인자와도 맞지 않는다.
pids_running() {
    ps -axo pid=,comm= | awk -v exe="$1" '{ pid = $1; sub(/^ *[0-9]+ +/, ""); if ($0 == exe) print pid }'
}

# 빌드 전에, 이 Debug 빌드로 실행 중인 앱만 종료한다. 실행 중인 앱의 번들을 빌드가 바꾸지 않게 한다(그 상태로 다시
# 링크하다 빌드가 실패한 적이 있다).
# `pkill -x Azimuth`(프로세스 이름)는 /Applications 설치본까지 끄므로 쓰지 않는다. 빌드가 실패해도 앱은 이미 꺼져 있다.
running=(${(f)"$(pids_running "$APP_EXEC")"})
if (( ${#running} )); then
    kill $running
    # 종료를 0.2초 간격으로 최대 10초 기다린다(busy-loop 금지).
    for i in {1..50}; do
        [[ -z "$(pids_running "$APP_EXEC")" ]] && break
        sleep 0.2
    done
    if [[ -n "$(pids_running "$APP_EXEC")" ]]; then
        echo "error: 실행 중인 Debug 빌드가 10초 안에 끝나지 않았습니다: $APP_EXEC" >&2
        exit 1
    fi
fi

# CODE_SIGNING_ALLOWED를 끄지 않는다 = Apple Development로 정상 서명.
xcodebuild \
    -project "$ROOT_DIR/Azimuth.xcodeproj" \
    -scheme Azimuth \
    -configuration Debug \
    -destination "platform=macOS" \
    CODE_SIGN_STYLE=Automatic \
    DEVELOPMENT_TEAM="$DEVELOPMENT_TEAM" \
    build

echo "Signed build: $APP_PATH"
codesign -dvvv "$APP_PATH" 2>&1 | grep -iE "^Authority=Apple Development|^TeamIdentifier" || true

open "$APP_PATH"
echo "Launched ✅ (Apple Development signed — Accessibility 권한 유지됨)"

# 다른 Azimuth(보통 /Applications 설치본)가 실행 중이면 알린다. 끄지는 않는다. 두 앱이 같은 전역 단축키를
# 등록할 수 있어, 단축키를 시험할 때는 그쪽을 먼저 종료하는 편이 낫다.
others=(${(f)"$(ps -axo comm= | awk -v exe="$APP_EXEC" -v name="${APP_EXEC:t}" \
    '{ n = split($0, part, "/"); if (part[n] == name && $0 != exe) print $0 }')"})
for other in $others; do
    echo "참고: 다른 Azimuth가 실행 중입니다: $other (단축키를 시험하려면 먼저 종료하세요)"
done
