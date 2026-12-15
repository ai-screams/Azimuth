# CI/CD

Azimuth의 지속적 통합·배포 구성 전체 개요. 워크플로 정의는 `.github/workflows/`, 릴리스 절차 상세는
[`RELEASING.md`](../RELEASING.md), 커버리지 정책은 [`Tests/AGENTS.md`](../Tests/AGENTS.md) 참조.

## 원칙
- **로컬 = CI 동치**: 모든 CI 검사는 `make` 타깃·git 훅으로 로컬에서도 동일하게 돌릴 수 있다. 머지 전 로컬 green이면 CI도 green.
- **검증된 것만 main/사용자에게**: 포맷·린트·빌드·테스트·커버리지·시크릿·SAST를 통과해야 머지, 서명·공증·검증을 통과해야 릴리스.
- **공급망 최소 신뢰**: 모든 GitHub Action은 commit SHA로 핀, 권한은 잡별 최소, 릴리스 secret은 승인 환경에 격리.

## 워크플로

### 1. `ci.yml` — 통합 검사 (push: main, 모든 PR)
러너: secret-scan은 `ubuntu-latest`(Xcode가 필요 없어 macOS 러너를 기다리지 않는다), lint-and-build는 `macos-26`. concurrency로 PR의 stale 실행은 취소(main은 유지).

| 잡 | 단계 |
|---|---|
| **secret-scan** | gitleaks 설치(릴리스 바이너리, 버전+SHA-256 고정) → 전체 히스토리 스캔(`gitleaks git`, fetch-depth 0) → SARIF를 Code Scanning에 업로드 → 누출 시 실패 |
| **lint-and-build** | Select Xcode(latest-stable) → SwiftFormat `--lint` → SwiftLint `--strict` → `xcodebuild ... CODE_SIGNING_ALLOWED=NO build` → **`make coverage`**(테스트 실행 + 순수 로직 라인 ≥ 90% 게이트) |

> CI 빌드는 ad-hoc(`CODE_SIGNING_ALLOWED=NO`) — 컴파일 검증용. 권한(AX) 동작은 CI에서 검증 불가(로컬 `make run` 서명 빌드).

### 2. `codeql.yml` — 정적 분석 SAST (push: main, `codeql.yml`을 바꾸는 PR, 수동 실행, 주간 cron)
러너 `macos-15`. CodeQL **Swift** 분석: init → `xcodebuild build`(컴파일 언어라 빌드 관찰 필요) → analyze. 결과는 **Security → Code scanning** 탭. 권한 `security-events: write`(최소).
PR은 `paths` 필터로 이 파일을 바꾸는 것만 분석한다(~15분). 이 파일이 쓰는 액션의 Dependabot bump가 여기에 걸려 merge 전에 한 번 돈다. 필수 체크는 아니다. 수동 실행은 `workflow_dispatch`(Actions 탭 Run workflow, `gh workflow run codeql.yml --ref <브랜치>`).

### 3. `release.yml` — 릴리스 (태그 `v*` 푸시)
러너 `macos-15`, **`environment: release`(승인 게이트)**, concurrency(진행 중 릴리스 비취소).

흐름: Developer ID 인증서 임포트 → `scripts/release.sh`(빌드·서명·공증·DMG) → **DMG 자가검증**(`codesign --verify`, `spctl -a -t open`, `stapler validate`) → **SHA-256 체크섬 생성** → **서명키 일치 게이트**(앱의 `SUPublicEDKey`가 `SPARKLE_ED_PRIVATE_KEY`와 짝인지 확인, 불일치 시 실패) → **Sparkle appcast 서명·생성**(EdDSA 개인키로 DMG 서명 + `appcast.xml`) → GitHub Release 생성(DMG + `.sha256` + `appcast.xml` 첨부, 노트 자동 생성).

> 자동 업데이트: 앱은 Sparkle로 `releases/latest/download/appcast.xml`(고정 URL)을 확인해 새 버전을 설치한다. Apple 공증 + Sparkle EdDSA 서명 2중 검증. 키/설정 상세는 [`RELEASING.md`](../RELEASING.md#auto-update-sparkle).
>
> 설계 메모:
> - **단일-항목 피드**: appcast는 매 릴리스 새 DMG 1건만 담는다("항상 최신 제공" 모델). 고정 URL이 항상 최신 릴리스의 appcast로 연결되므로 "내 버전보다 새 게 있나" 판정에 충분하다(델타 업데이트·다채널은 미사용). 의도된 설계.
> - **generate_appcast 출처**: 별도 tarball 다운로드(미검증) 대신 **SPM이 `Package.resolved`에 핀해 체크섬 검증으로 받아둔 Sparkle 아티팩트**의 도구를 쓴다(서명키 옆에서 도는 코드의 공급망 위험 제거).
> - **CFBundleVersion**: Sparkle 버전 비교용으로 `release.sh`가 **git 커밋 수(단조 증가 정수)** 를 주입한다(SemVer 문자열은 `-rc`/`-dev`서 비교가 꼬일 수 있어 회피). 표시 버전은 `MARKETING_VERSION`(태그 SemVer). 그래서 release 체크아웃은 `fetch-depth: 0`. **210 이상을 유지해야 한다** — 레거시판(10.13~12)은 빌드 번호 `209.N`을 쓰고, 13 이상으로 올린 레거시 사용자는 본판 번호가 더 클 때만 본판으로 옮겨 온다.
> - **레거시판**: `legacy/10.13` 브랜치의 `release-legacy.yml`이 `legacy-v*` 태그로 따로 낸다(최신 릴리스를 차지하지 않고 `legacy-feed` 릴리스의 appcast만 갱신). 본판 `release.yml`의 `v*` 태그와 겹치지 않는다.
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
| 코드 취약점 | — | CodeQL(main 푸시, `codeql.yml`을 바꾸는 PR) | — | **CodeQL(주간)** |
| 서명/공증 | — | — | **자가검증+staple** | — |
| 무결성 | — | — | **SHA-256 체크섬** | — |

## 로컬 대응(make / git hook)
- `make lint` · `make build` · `make test` · `make coverage` — CI와 동일 검사.
- `make secrets`(= `scripts/secret-scan.sh`) — gitleaks 디렉터리 스캔.
- pre-commit 훅(`.githooks/pre-commit`, `make install-hooks`로 활성): **gitleaks(staged) → SwiftFormat → SwiftLint**.

## 공급망·유지보수
- **모든 액션 SHA 핀**(태그 변조 방지). 버전 주석은 그 SHA를 가리키는 정확한 태그(`# v7.0.1`)로 쓰고, **Dependabot**(`.github/dependabot.yml`, github-actions, 주간)이 SHA와 함께 갱신한다. `# v7`처럼 큰 버전만 쓰면 minor·patch bump에서 바뀔 문자열이 없어 주석이 그대로 남고, 큰 버전 태그가 앞으로 옮겨가면 핀과 다른 커밋을 가리킨다.
- **CI 도구 바이너리 고정**: gitleaks·SwiftFormat·SwiftLint는 brew(항상 최신) 대신 릴리스 바이너리를 버전+SHA-256으로 받는다(`ci.yml`). Dependabot이 올리지 않으므로 버전과 체크섬을 함께 손으로 갱신하고 로컬 brew 버전과 맞춘다.
- 러너 `macos-15` 고정(재현성). Xcode는 `setup-xcode`로 latest-stable.

## 활성화에 필요한 저장소 설정 (코드 아님 — 관리자 수행)
1. **브랜치 보호**(Settings → Rules, 저장소 ruleset `main`·`legacy/10.13`): 직접 푸시·강제 푸시·삭제 금지, PR 필수, **squash 병합만**(linear history), 필수 상태 체크(`lint-and-build`, `secret-scan`, `gitleaks`, `release-scripts`) 통과 강제. 리뷰어 승인 수는 0(관리자 1인). (CodeQL은 PR이 아닌 push·주간 실행이라 PR 필수 체크에 넣지 않는다.)
2. **`release` 환경**(Settings → Environments): required reviewer + 환경 scoped secret 6개(`DEVELOPER_ID_CERT_P12`, `DEVELOPER_ID_CERT_PASSWORD`, `APPLE_TEAM_ID`, `APPLE_ID`, `APPLE_APP_PASSWORD`, `SPARKLE_ED_PRIVATE_KEY`).
3. **태그 보호**(Settings → Rules, 저장소 ruleset): `v*`·`legacy-v*`·`legacy-rc-v*`·`legacy-feed`는 관리자만 만들 수 있고("release tags: create"), 누구도 옮기거나 지울 수 없다("release tags: immutable", 예외 없음). `release` 환경은 이 태그 패턴(`v*`, `legacy-v*`, `legacy-rc-v*`)에서만 배포된다. 그리고 **GitHub native Secret scanning + Push protection** 토글.

## 릴리스 방법
```
git tag vX.Y.Z && git push origin vX.Y.Z
```
→ `release` 환경 승인 후 빌드·서명·공증·검증·체크섬·Release 발행. 앱 버전은 태그에서 주입(`release.sh`).
완전 자동 시맨틱 버저닝(release-please 등)은 현재 미도입(수동 태그). 자세한 정책 결정은 내부 백로그 참조.
