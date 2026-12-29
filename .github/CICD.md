# CI/CD

Azimuth의 지속적 통합·배포 구성 전체 개요. 워크플로 정의는 `.github/workflows/`, 릴리스 절차 상세는
[`RELEASING.md`](../RELEASING.md), 커버리지 정책은 [`Tests/AGENTS.md`](../Tests/AGENTS.md) 참조.

> **레거시 브랜치(`legacy/10.13`, macOS 10.13~12).** 이 브랜치의 워크플로는 본판과 다르다 — 아래
> [레거시 브랜치](#레거시-브랜치-legacy1013) 절이 우선한다. 본판(main) 설명은 main의 이 파일이 출처다.

## 원칙
- **로컬 = CI 동치**: 모든 CI 검사는 `make` 타깃·git 훅으로 로컬에서도 동일하게 돌릴 수 있다. 머지 전 로컬 green이면 CI도 green.
- **검증된 것만 main/사용자에게**: 포맷·린트·빌드·테스트·커버리지·시크릿·SAST를 통과해야 머지, 서명·공증·검증을 통과해야 릴리스.
- **공급망 최소 신뢰**: 모든 GitHub Action은 commit SHA로 핀, 권한은 잡별 최소, 릴리스 secret은 승인 환경에 격리.

## 워크플로

### 1. `ci.yml` — 통합 검사 (push: main, 모든 PR)
러너: secret-scan은 `ubuntu-latest`(Xcode가 필요 없어 macOS 러너를 기다리지 않는다), lint-and-build는 `macos-15`. concurrency로 PR의 stale 실행은 취소(main은 유지).

| 잡 | 단계 |
|---|---|
| **secret-scan** | gitleaks 설치(릴리스 바이너리, 버전+SHA-256 고정) → 전체 히스토리 스캔(`gitleaks git`, fetch-depth 0) → SARIF를 Code Scanning에 업로드 → 누출 시 실패 |
| **lint-and-build** | Select Xcode(latest-stable) → SwiftFormat `--lint` → SwiftLint `--strict` → `xcodebuild ... CODE_SIGNING_ALLOWED=NO build` → **`make coverage`**(테스트 실행 + 순수 로직 라인 ≥ 90% 게이트) |

> CI 빌드는 ad-hoc(`CODE_SIGNING_ALLOWED=NO`) — 컴파일 검증용. 권한(AX) 동작은 CI에서 검증 불가(로컬 `make run` 서명 빌드).

### 2. `codeql.yml` — 정적 분석 SAST (push: main, 주간 cron)
러너 `macos-15`. CodeQL **Swift** 분석: init → `xcodebuild build`(컴파일 언어라 빌드 관찰 필요) → analyze. 결과는 **Security → Code scanning** 탭. 권한 `security-events: write`(최소).

### 3. `release.yml` — 릴리스 (태그 `v*` 푸시)
러너 `macos-15`, **`environment: release`(승인 게이트)**, concurrency(진행 중 릴리스 비취소).

흐름: Developer ID 인증서 임포트 → `scripts/release.sh`(빌드·서명·공증·DMG) → **DMG 자가검증**(`codesign --verify`, `spctl -a -t open`, `stapler validate`) → **SHA-256 체크섬 생성** → **서명키 일치 게이트**(앱의 `SUPublicEDKey`가 `SPARKLE_ED_PRIVATE_KEY`와 짝인지 확인, 불일치 시 실패) → **Sparkle appcast 서명·생성**(EdDSA 개인키로 DMG 서명 + `appcast.xml`) → GitHub Release 생성(DMG + `.sha256` + `appcast.xml` 첨부, 노트 자동 생성).

> 자동 업데이트: 앱은 Sparkle로 `releases/latest/download/appcast.xml`(고정 URL)을 확인해 새 버전을 설치한다. Apple 공증 + Sparkle EdDSA 서명 2중 검증. 키/설정 상세는 [`RELEASING.md`](../RELEASING.md#auto-update-sparkle).
>
> 설계 메모:
> - **단일-항목 피드**: appcast는 매 릴리스 새 DMG 1건만 담는다("항상 최신 제공" 모델). 고정 URL이 항상 최신 릴리스의 appcast로 연결되므로 "내 버전보다 새 게 있나" 판정에 충분하다(델타 업데이트·다채널은 미사용). 의도된 설계.
> - **generate_appcast 출처**: 별도 tarball 다운로드(미검증) 대신 **SPM이 `Package.resolved`에 핀해 체크섬 검증으로 받아둔 Sparkle 아티팩트**의 도구를 쓴다(서명키 옆에서 도는 코드의 공급망 위험 제거).
> - **CFBundleVersion**: Sparkle 버전 비교용으로 `release.sh`가 **git 커밋 수(단조 증가 정수)** 를 주입한다(SemVer 문자열은 `-rc`/`-dev`서 비교가 꼬일 수 있어 회피). 표시 버전은 `MARKETING_VERSION`(태그 SemVer). 그래서 release 체크아웃은 `fetch-depth: 0`.
> - **릴리스 노트**: appcast `<item>`에 `sparkle:releaseNotesLink`(이 릴리스의 GitHub 태그 페이지)를 주입 → 업데이트 창에서 변경점을 본다.
> - **prerelease 태그**: 하이픈 포함 태그(`v1.2.0-rc1`·`-beta`)는 `prerelease: true`로 발행 → GitHub "latest" 및 `releases/latest/download/appcast.xml` 피드에서 자동 제외(정식 `vX.Y.Z`만 사용자에게 노출).

활성화·secret·환경 설정은 [`RELEASING.md`](../RELEASING.md) 참조.

## 품질·보안 방어 레이어

| 차원 | 커밋 전(로컬 훅) | PR/푸시(CI) | 릴리스 | 상시 |
|---|---|---|---|---|
| 시크릿 | gitleaks(staged) | gitleaks(전체 히스토리)+SARIF | — | Gitleaks GitHub App, (선택)GitHub native secret scanning |
| 포맷/린트 | SwiftFormat+SwiftLint | SwiftFormat+SwiftLint(strict) | — | — |
| 빌드 | — | xcodebuild | release.sh archive | — |
| 테스트 | — | `make coverage`(테스트 실행) | — | — |
| 커버리지 | (`make coverage` 수동) | **≥ 90% 게이트** | — | — |
| 코드 취약점 | — | — | — | **CodeQL(주간+PR)** |
| 서명/공증 | — | — | **자가검증+staple** | — |
| 무결성 | — | — | **SHA-256 체크섬** | — |

## 로컬 대응(make / git hook)
- `make lint` · `make build` · `make test` · `make coverage` — CI와 동일 검사.
- `make secrets`(= `scripts/secret-scan.sh`) — gitleaks 디렉터리 스캔.
- pre-commit 훅(`.githooks/pre-commit`, `make install-hooks`로 활성): **gitleaks(staged) → SwiftFormat → SwiftLint**.

## 공급망·유지보수
- **모든 액션 SHA 핀**(태그 변조 방지). 버전 주석(`# v7` 등)은 **Dependabot**(`.github/dependabot.yml`, github-actions, 주간)이 SHA와 함께 갱신.
- **CI 도구 바이너리 고정**: gitleaks·SwiftFormat·SwiftLint는 brew(항상 최신) 대신 릴리스 바이너리를 버전+SHA-256으로 받는다(`ci.yml`). Dependabot이 올리지 않으므로 버전과 체크섬을 함께 손으로 갱신하고 로컬 brew 버전과 맞춘다.
- 러너 `macos-15` 고정(재현성). Xcode는 `setup-xcode`로 latest-stable.

## 활성화에 필요한 저장소 설정 (코드 아님 — 관리자 수행)
1. **브랜치 보호**(Settings → Rules, 저장소 ruleset `main`·`legacy/10.13`): 직접 푸시·강제 푸시·삭제 금지, PR 필수, **squash 병합만**(linear history), 필수 상태 체크(`lint-and-build`, `secret-scan`, `gitleaks`, `release-scripts`) 통과 강제. 리뷰어 승인 수는 0(관리자 1인). (CodeQL은 PR이 아닌 push·주간 실행이라 PR 필수 체크에 넣지 않는다.)
2. **`release` 환경**(Settings → Environments): required reviewer + 환경 scoped secret 6개(`DEVELOPER_ID_CERT_P12`, `DEVELOPER_ID_CERT_PASSWORD`, `APPLE_TEAM_ID`, `APPLE_ID`, `APPLE_APP_PASSWORD`, `SPARKLE_ED_PRIVATE_KEY`).
3. **태그 보호**(Settings → Rules, 저장소 ruleset): `v*`·`legacy-v*`·`legacy-rc-v*`·`legacy-feed`는 관리자만 만들 수 있고("release tags: create"), 누구도 옮기거나 지울 수 없다("release tags: immutable", 예외 없음). `release` 환경은 이 태그 패턴(`v*`, `legacy-v*`, `legacy-rc-v*`)에서만 배포된다. 그리고 **GitHub native Secret scanning + Push protection** 토글.

## 레거시 브랜치 (`legacy/10.13`)

| 워크플로 | 차이 |
| -- | -- |
| `ci.yml` | `legacy/10.13` push·PR. Sparkle 2.9.6 고정 단언(`scripts/legacy-sparkle-pin.sh`), Xcode **26.3(17C529) 고정·단언**(27은 12.0 미만 타깃 거부). Debug+Release 빌드, Release 번들에 10.13 런타임 동봉(ad-hoc) 뒤 **서명 없는 번들 게이트**(`scripts/legacy-bundle-gate.sh`) |
| `codeql.yml` | `legacy/10.13` push, Xcode 26.3. 주간 실행 없음(schedule은 기본 브랜치 파일로만 돈다) |
| `release-legacy.yml` | 태그 `legacy-vX.Y.Z-N`(N은 레거시 채널 전체 일련번호, 기존 최대보다 커야 함). 승인 → 본판 latest 단언 → `release.sh`(런타임 동봉 + `--signed` 게이트 + 공증) → DMG 검증·체크섬·EdDSA 키 짝 → **버전 순서 게이트**(Sparkle 비교기: 직전 레거시 < 후보 < live 본판. 같음은 라이브 피드가 같은 태그를 가리킬 때의 재실행만) → appcast(모든 항목 macOS 10.13.0~12.99.99) → 버전 릴리스(`make_latest: false`) → **`legacy-feed` 릴리스의 `appcast.xml` 갱신**(없으면 `--latest=false`로 생성. 자산이 있으면 백업 필수, 교체·대조 실패 시 옛 appcast 되올림, 고정 주소를 내려받아 바이트 대조) → 본판 latest 불변 단언. 잡을 둘로 나눈다: `build`(읽기 권한, `release` 환경 승인·서명 secret) → `publish`(쓰기 권한, secret 없음). **RC**: 태그 `legacy-rc-vX.Y.Z-N`은 `build`만 돌아 공증 DMG·appcast를 **Actions 산출물로만** 남긴다 — 게시·`legacy-feed` 변화 없음, 권한상 게시 불가. 앱은 같은 N의 실제 태그와 같은 버전·빌드 번호. 실기 RC 게이트는 이 산출물로 본다. 정식 태그는 같은 N의 RC 태그가 **같은 커밋**에 있어야만 진행된다(RC 뒤 변경 = 새 N) |

- 앱은 13+에서 본판 피드, 미만에서 `releases/download/legacy-feed/appcast.xml`을 읽는다(`Azimuth/Shared/UpdateFeed.swift`).
  레거시 빌드 번호 `209.N`은 본판(커밋 수, 210+)보다 늘 작아 13+ 사용자는 본판으로 옮겨 간다.
- 브랜치 보호·`release` 환경은 main과 같게 설정한다(필수 체크 `lint-and-build`·`secret-scan`).

## 릴리스 방법
```
git tag vX.Y.Z && git push origin vX.Y.Z
```
→ `release` 환경 승인 후 빌드·서명·공증·검증·체크섬·Release 발행. 앱 버전은 태그에서 주입(`release.sh`).
완전 자동 시맨틱 버저닝(release-please 등)은 현재 미도입(수동 태그). 자세한 정책 결정은 내부 백로그 참조.
