<!-- Parent: ../AGENTS.md -->
<!-- Generated: 2026-06-19 | Updated: 2026-12-11 -->

# Hotkeys

## Purpose
Global hotkeys. Registers system-wide hotkeys through Carbon's `RegisterEventHotKey` and maps key combinations onto all 34 commands with presets (Standard/Vim). Supports custom shortcut overrides and disabling by group or by command.

## Key Files
| File | Description |
|------|-------------|
| `HotkeyService.swift` | `@MainActor` Carbon wrapper. `register` / `unregisterAll` / `reload(_:perform:)`. A single `InstallEventHandler` (`GetApplicationEventTarget`) plus the `nonisolated` C callback `hotkeyEventHandler`, which dispatches via `MainActor.assumeIsolated`. Signature `'AZMT'` |
| `HotkeyPreset.swift` | `nonisolated`. `HotkeyBinding` (command/keyCode/modifiers, with `shortcut` as a `HotkeyShortcut`) + `HotkeyPreset` (`.standard` / `.vim`). A layered keymap: ⌃⌥ for halves, maximize, undo, center and the numeric splits (1/3, 2/3); ⌃⌥⌘ for moves; ⌃⌥⇧ for relative halves and two-thirds; ⌃⌥⌘⇧ for display moves. Vim replaces the arrow keys with H/J/K/L and undo with U |
| `BindingResolver.swift` | `nonisolated`. Merges user overrides (custom shortcuts) into the preset's default bindings, drops disabled commands and groups, and returns the final `[HotkeyBinding]`. Called by `AppDelegate.reloadHotkeys` |
| `HotkeyShortcut.swift` | The custom-shortcut value type. Stores, compares and serializes keyCode and modifiers. The value type behind `PreferencesStore.customShortcuts`. `keycapLabels` gives one label per modifier plus one for the key (never split from `displayString`, so `F12` and `Space` stay one keycap) for `UI/KeycapsView` |
| `CarbonModifier.swift` | Utility converting Carbon modifier constants to NSEvent modifier flags |
| `CheatSheetPolicy.swift` | `nonisolated`, in the harness (#182). `CheatSheetKeyboard` (U.S. rows of Carbon key codes; one fill key per row so every row ends at the same width; the key size and spacing the view draws, kept here so the hover test checks the real gap), `CheatSheetLayer.make` (bindings whose modifiers match exactly; nil when the combination has none, so ⇧ alone while typing shows nothing; keys off the map go to `others`), `CheatSheetTrigger.reduce` (idle → pending → shown, `suppressed` after a key press until the combination changes or is released) `CheatSheetDelay` (0.5 / 0.8 / 1.2 s, unknown stored values read as 0.8) and `CheatSheetHover.scale` (#226: a hovered key grows up to 1.1× but at most 3 pt per side, so it never reaches a neighbour across the 4 pt gap; Space stays near 1.01×) |
| `CheatSheetController.swift` | `@MainActor`. Global and local `NSEvent` monitors for `.flagsChanged` and `.keyDown` feed the trigger; uses only the modifier mask and the fact that a key went down, never the key code or characters. A one-shot `Timer` for the delay. The panel is borderless, `.nonactivatingPanel`, level `.statusBar`, on all Spaces (`NSPanel(overlayLevel:floating:)`, `Shared/NSPanel+Overlay.swift`); shown with `orderFrontRegardless` so the front app keeps focus, centered on the screen with the mouse. It takes clicks (#226): the panel never becomes key, so every click is a first click on an inactive window and `FirstClickHostingView` accepts it (`acceptsFirstMouse`; SwiftUI `allowsWindowActivationEvents` needs macOS 15). It subclasses `NSHostingView<CheatSheetPanelContent>`, not a generic `<Content>`: Xcode 26.3 crashed optimizing the generic subclass's deinit in Release. A clicked key calls the `run` closure, which is `AppDelegate.runCommand`, the hotkey path: `commandRan()` hides the panel, then the command targets the front app, which keeps focus. Clicks on the panel no longer reach the window below it. `AppDelegate.updateCheatSheet` turns it on only when enabled, trusted and hotkeys are not suspended |

## For AI Agents

### Working In This Directory
- To expose a new command on a hotkey, add a `HotkeyBinding` to `HotkeyPreset.bindings`. `BindingResolver` only accepts overrides for commands present in `menuCommands`, so a command missing from the preset bindings cannot receive a custom shortcut either. Keep **key combinations unique** within both presets (a collision means one registration is rejected or skipped).
- Key codes are Carbon virtual key codes (`kVK_*`) and modifiers are Carbon constants (`controlKey|optionKey|cmdKey|shiftKey`). Do not confuse them with NSEvent modifiers.
- The Carbon callback arrives on the main run loop, so it enters through a `nonisolated` function plus `MainActor.assumeIsolated` (keep this pattern).
- Re-register after a preset change with `HotkeyService.reload`. `AppDelegate.reloadHotkeys` reads `PreferencesStore.activePreset` and calls it.

### Testing Requirements
- Registration is affected by permissions and by conflicts with other software, so verify it live with `make run`.
- The cheat sheet's monitors receive other apps' events with Accessibility alone (no Input Monitoring prompt, seen on macOS 27 with a signed build). Check it by hand: hold ⌃⌥ in another app (shows after the delay, hides on release), a quick ⌃⌥← shows nothing, a command key while shown hides it and moves the window, typing works right after release, and clicking a bound key while still holding the modifiers runs it once, closes the sheet and leaves typing in the front app (seen on macOS 27 with a signed build; the first click on macOS 14 is not yet checked).
- **Binding uniqueness is checked by `make test`** (`Tests/CommandEngineTests+Hotkeys.swift`): that both presets cover all 34 `menuCommands` exactly once, and that no combination repeats within a preset. An older version of this document claimed the check happened "at build time" — no such check existed; in practice `RegisterEventHotKey` failed for individual bindings at runtime and only left a log line.
- `BindingResolver`, `HotkeyPreset`, `HotkeyShortcut`, `CarbonModifier` and `CheatSheetPolicy` are in the harness (`scripts/harness-sources.sh`). Override merging, the disabled filter, conflict detection, display strings and Codable round-trips are all pinned by tests.

### Common Patterns
- A failed registration (`RegisterEventHotKey != noErr`) logs and skips — it never blocks the whole app. Combinations already taken by the system or another app are skipped naturally.

## Dependencies

### Internal
- `Commands/WindowCommand` (what bindings point at), `Preferences/PreferencesStore` (the active preset, via `AppDelegate`), `Shared/Log`.

### External
- Carbon.HIToolbox (hotkeys), Cocoa, os (Logger).

<!-- MANUAL: -->
