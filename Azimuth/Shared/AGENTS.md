<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-06-19 | Updated: 2026-12-11 -->

# Shared

## Purpose
Coordinate conversion, value types, errors and logging utilities shared across layers.

## Key Files
| File | Description |
|------|-------------|
| `CoordinateSpace.swift` | `@MainActor`. Converts rects between AX (top-left origin, Y down) and Cocoa (bottom-left origin, Y up). The flip is an involution taken against the height of **the display that owns the global origin (0,0)**, so `flip` works in both directions. `axWorkArea(of:)` converts an NSScreen visibleFrame into an AX work area (including a zero-size guard) and is shared by `WorkAreaResolver` and `WindowAccess/DisplayResolver` |
| `BundleVersion.swift` | The `Bundle` extension `displayVersion(prefix:)`. Assembles `CFBundleShortVersionString` (plus the build number) into a display string. Used by `Settings/SettingsModel` (About pane) so the version string is not duplicated |
| `UpdateVersionText.swift` | Pure, harness-tested version text for **Sparkle's update window only**: `label` → `v1.7.2`, `v1.7.2 Legacy N` for a legacy `209.N` build (`legacySequence`); `pair` adds `(build)` to both sides only when the two labels come out identical. About/Settings keep `BundleVersion` ("Version 1.7.2"). Shared verbatim with `legacy/10.13` |
| `NSApplication+BringToFront.swift` | `NSApp.bringToFront()` — the one place that activates the app before showing a window or popover (About, Settings, first-run guide). It calls the macOS 14 cooperative `activate()`, which the system may decline while the user is working in another app, so callers are paths where the user just chose Azimuth (menus, buttons, reopen, first launch). Verify any new caller from a global hotkey (the #183 palette) on a real machine |
| `NSWindow+CenterOnMouseScreen.swift` | `centerOnMouseScreen()` — places Azimuth's own windows (Settings, the practice window) at the center of the screen holding the mouse, so they are not opened on another display. `NSScreen.underMouse` (that screen, else main) is also where the command palette opens when it cannot read the target window |
| `NSPanel+Overlay.swift` | `NSPanel(overlayLevel:floating:contentRect:)` — the shared setup of the untitled panels Azimuth shows over other apps (cheat sheet, command palette, palette outline): `.borderless` + `.nonactivatingPanel` (no activation, no Dock icon), all Spaces and full-screen apps, out of window cycling and Mission Control, not hidden on deactivate, clear background. Each caller sets its own level, clicks, key and shadow. `floating` (`isFloatingPanel`) is set **before** the level because AppKit resets the level when it changes (on → `.floating`, off → normal). Not generic on purpose: Xcode 26.3 crashed optimizing a generic `NSHostingView` subclass (v2.1.0) |
| `AboutContent.swift` | `nonisolated`. The About text, tagline, the four links (with tint) and the copyright, used by the Settings About pane (the app menu's "About Azimuth" opens that pane) |
| `WindowFrame.swift` | **(in the harness)** `nonisolated`. The `WindowFrame` value type (origin/size → rect) plus `WindowResolutionError` (permission, full screen, subrole, messaging timeout, AX codes and so on, each with an English `userFacingMessage`) |
| `WindowCommandError.swift` | **(in the harness)** `nonisolated`. The top-level command execution error (`resolution` / `workAreaUnavailable` / `notMovable` / `applyFailed` / `noUndoState` / `resolveBudgetExceeded`) plus `userFacingMessage`. The `Result.commandError` extension (the error on failure, nil on success) lives here too — it produces the feedback policy's input |
| `AXMessagingTimeout.swift` | `nonisolated`. Owns the AX messaging timeout values (`resolve` 0.5s / `write` 2.0s) and **the invariant between them**. Also holds `clampedResolve` for Advanced settings (folding 0, negatives, NaN and out-of-range values away safely — AX reads 0 as "return to the 6-second default") and `ResolveTimeoutChoice`, which bundles each value with its display string so an index can never drift. The values are applied in two places, `WindowAccess/FocusedWindowResolver` (entering resolution) and `WindowFrameWriter` (just before a set), but they are defined only here. The whole-resolution budget `resolveBudget(for:)` = `resolveReadCount` (6, the AX round trips a standard window needs) × the user's timeout also lives here — it removed the defect where, as a fixed constant, picking Patient increased silent failures. The file imports only Foundation, so it is in the test harness, and `make test` enforces `write >= resolve` (violating it would make the write-stage raise *lower* the bound, with no compile error) and `resolveBudget(for: resolve) == 3.0` (violating it would diverge from the previous hardcoded constant and silently change behavior for Balanced users). The write-retry budget `writeRetryBudget(for:)` (= `resolveBudget(for:)` + `write`, 5s by default) is here as well — both budgets are measured from the **start of the command**, and `make test` pins their values at all three timeouts (Quick, Balanced, Patient) as literals |
| `BoundedIntSetting.swift` | **(in the harness)** `nonisolated`. An integer setting's range and default (#170). `clamped` for stored values, `parse` for a settings number field (trims spaces, clamps; nil for non-numbers, so the field reverts instead of `integerValue` reading "abc" as 0) |
| `RecentKeys.swift` | **(in the harness)** `nonisolated`, generic. LRU order for per-window stores (#170): `touch` moves a key to most recent, `evict(over:)` returns the least recent keys beyond a capacity (several at once when it was lowered). `WindowUndoStore` and `SnapStateStore` use it with `WindowAccess/WindowKey` (it carries an `AXUIElement`); tests use `Int` |
| `ConcentricRadius.swift` | **(in the harness)** `nonisolated`. #179 inner corner radius: `max(minimum, outer - inset)`, so an element at the edge shares the outer curve's center and a deep one keeps a minimum. Read through `UI/AdaptiveShapes` |
| `Log.swift` | `os.Logger` categories (`app`, `windows`) under the subsystem `com.aiscream.Azimuth` |

## For AI Agents

### Working In This Directory
- `CoordinateSpace` takes its reference height from **the display that owns the origin**, not `NSScreen.screens.first` (on a multi-monitor setup, `first` is not guaranteed to be the main display). Do not break that assumption.
- User-facing strings live in each error enum's `userFacingMessage` (English — they appear verbatim in the status-bar menu and in notifications; localization will come later in one pass). Add a case and its message here for a new failure reason.
- `os.Logger` output does not show up in this environment's `log show`. When diagnosing, use stderr from a direct run, or CGWindowList.

### Testing Requirements
- Pure value and error types. Confirm compilation with `make build`. Coordinate conversion is verified live with `make run`.

### Common Patterns
- Errors are `Equatable` enums so branching stays explicit. Display names and messages are computed properties.

## Dependencies

### Internal
- Nearly every layer depends on this one (errors, coordinates, logging).

### External
- AppKit (NSScreen), CoreGraphics, Foundation, os.

<!-- MANUAL: -->
