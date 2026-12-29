<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-06-19 | Updated: 2026-12-15 -->

# .github

## Purpose
GitHub Actions CI/CD configuration. **See [`CICD.md`](CICD.md) for the full overview, the security layers and the repository settings.**

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `workflows/` | `ci.yml` (combined checks) · `codeql.yml` (SAST) · `release.yml` (releases) |

## Key Files
| File | Description |
|------|-------------|
| `CICD.md` | The complete CI/CD document (workflows, defense layers, local equivalents, repository settings, how to release) |
| `workflows/ci.yml` | `push: main` plus PRs. **secret-scan** on `ubuntu-latest` (gitleaks pinned by version + SHA-256, SARIF upload; it needs no Xcode, so it does not wait for a macOS runner) and **lint-and-build** on `macos-26` (SwiftFormat → SwiftLint strict → xcodebuild → Sparkle version-displayer check (`scripts/sparkle-adapter-check.sh`) → `make coverage` with the ≥90% gate). Concurrency cancels stale PR runs |
| `workflows/codeql.yml` | CodeQL **Swift** SAST: on push to main, weekly, on demand (`workflow_dispatch`), and on PRs that change `codeql.yml` itself (a `paths` filter), so a Dependabot bump of an action it uses runs once before merge. Not a required check. init → build → analyze → Security/Code scanning |
| `workflows/release.yml` | Tag `v*` → the `environment: release` approval gate → build, sign, notarize, **DMG self-verification**, **SHA-256 checksum**, **EdDSA signing-key match gate**, **Sparkle appcast signing and generation**, then publish the Release |
| `dependabot.yml` | Weekly github-actions updates (refreshing the SHA pins) for `main`, plus a second entry with `target-branch: legacy/10.13` for the legacy branch (Dependabot reads this file only from the default branch; see `LEGACY.md`) |
| `FUNDING.yml` | The source for the repo's ♡ Sponsor button: `github: [ai-screams]` (organization Sponsors) + `ko_fi: pignuante`. The button also requires the repo's **Settings → Features → Sponsorships** toggle |
| `CODEOWNERS` | Code owners (automatic reviewer assignment) |
| `PULL_REQUEST_TEMPLATE.md` | The default PR body template, including a **Legacy build** section (port needed or not, see `LEGACY.md`). Kept identical on both branches (`scripts/shared-with-legacy.txt`) |

## For AI Agents

### Working In This Directory
- CI runs the same checks as local `make lint` / `make build` / `make test`. Getting them green locally before merging prevents CI failures.
- CI builds with `CODE_SIGNING_ALLOWED=NO` (ad-hoc, no signing needed) because its purpose is compile verification. Permission behavior cannot be verified in CI — use local `make run`.
- Keep secrets out of the code (gitleaks blocks them). Never commit `.docs/`.

### Testing Requirements
- When changing a workflow, open a PR and verify it through the Actions result.

### Common Patterns
- gitleaks runs with `continue-on-error` so its SARIF can be uploaded, and a separate step decides the failure.

## Dependencies

### External
- GitHub Actions, xcodebuild. gitleaks / SwiftFormat / SwiftLint: release binaries pinned by version + SHA-256 in CI (Dependabot does not bump them), brew locally.

<!-- MANUAL: -->
