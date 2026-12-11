<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-06-19 | Updated: 2026-12-11 -->

# Preferences

## Purpose
Persistence for user settings. A thin wrapper over UserDefaults.

## Key Files
| File | Description |
|------|-------------|
| `PreferencesStore.swift` | `@MainActor`. `activePreset: HotkeyPreset` (key `activeHotkeyPreset`, default `.standard`), `soundFeedbackEnabled: Bool` (key `soundFeedbackEnabled`, defaults to true when unset — `bool(forKey:default:)` checks `object(forKey:)` for nil to tell "unset" from "false", and the other default-true flags read through it too), `notifyOnCommandFailure: Bool` (key `notifyOnCommandFailure`, default false — opt-in, and the notification authorization is requested only at the moment it is switched on), `undoDepth: Int` (key `undoDepth`, default 5, 1–20) and `undoWindowCapacity: Int` (key `undoWindowCapacity`, default 64, 1–256) — both from `UndoHistory`'s `BoundedIntSetting`s, default when unset and clamped on both read and write (#170), `cheatSheetEnabled: Bool` (key `cheatSheetEnabled`, default true) and `cheatSheetDelay: CheatSheetDelay` (key `cheatSheetDelayMilliseconds`, stored as milliseconds, unknown values read as 0.8 s) (#182), `commandPaletteEnabled` (default true), `commandPaletteShortcut` (key `commandPaletteShortcut`, JSON `HotkeyShortcut`; the default ⌃⌥P is never stored, so `hasCustomCommandPaletteShortcut` is just "a value is stored"; unreadable data reads as the default) and `commandPaletteRecent` (identifiers, newest first, capped at 5) (#183) |

## For AI Agents

### Working In This Directory
- To add a setting: a private key constant plus a computed property (get/set). If a Bool needs to default to true, guard with `object(forKey:) != nil` to detect "unset" (plain `bool(forKey:)` returns false when unset).
- Everything is `@MainActor` (a single app-wide instance owned and injected by `AppDelegate`).

### Testing Requirements
- `make build` for compilation. Behavior is verified live (switching presets re-registers hotkeys; toggling feedback turns the beep on and off).

### Common Patterns
- Raw representations are stored as String (an enum rawValue) or Bool. A failed or unset read falls back to a safe default.

## Dependencies

### Internal
- `Hotkeys/HotkeyPreset` (the active preset type). Consumers: `AppDelegate` (hotkey reload, beep gating), `Settings/SettingsModel` and `Settings/ShortcutsSettingsModel` (UI).

### External
- Foundation (UserDefaults).

<!-- MANUAL: -->

<!-- MANUAL -->
- `resolveTimeout` (Float, Advanced settings): the AX resolution-stage messaging timeout in seconds. **Pass it through `AXMessagingTimeout.clampedResolve` on both read and write** — the stored value can be hand-edited, and AX reads 0 as "return to the global default (6s)", so leaving it alone would silently make the default behavior worse simply because a setting exists.

<!-- 2026-09-26 -->
- `didAttemptAccessibilityPrompt`: whether the Accessibility alert was **requested** (not shown or granted). Migrated once in `init` before onboarding runs — see `Permissions/AccessibilityRequestPolicy`. `PreferencesStore` (and `Shared/Log.swift`) are in the test harness; `testPreferencesStore` pins defaults, persistence and clamping.
