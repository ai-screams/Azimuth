# Azimuth

<!-- Release & install -->
[![Download](https://img.shields.io/badge/Download-.dmg-1a2a4a?logo=apple&logoColor=white)](https://github.com/ai-screams/Azimuth/releases/latest)
[![Latest release](https://img.shields.io/github/v/release/ai-screams/Azimuth?sort=semver&color=1a2a4a)](https://github.com/ai-screams/Azimuth/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/ai-screams/Azimuth/total?color=1a2a4a&label=downloads)](https://github.com/ai-screams/Azimuth/releases)
[![Homebrew](https://img.shields.io/badge/Homebrew-ai--screams%2Ftap-F9AB00?logo=homebrew&logoColor=white)](#homebrew)

<!-- Built with -->
[![Platform](https://img.shields.io/badge/macOS-14%2B%20%C2%B7%20older%2010.13--13-555555?logo=apple&logoColor=white)](#requirements)
[![Swift](https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white)](https://swift.org)
[![AppKit](https://img.shields.io/badge/AppKit-1a2a4a?logo=apple&logoColor=white)](https://developer.apple.com/documentation/appkit)
[![Auto-update](https://img.shields.io/badge/Auto--update-Sparkle-8A4FFF)](https://sparkle-project.org)
[![Notarized](https://img.shields.io/badge/Notarized-Apple-000000?logo=apple&logoColor=white)](#install)

<!-- Project & support -->
[![CI](https://github.com/ai-screams/Azimuth/actions/workflows/ci.yml/badge.svg)](https://github.com/ai-screams/Azimuth/actions/workflows/ci.yml)
[![License](https://img.shields.io/github/license/ai-screams/Azimuth?color=1a2a4a)](LICENSE)
[![PRs welcome](https://img.shields.io/badge/PRs-welcome-brightgreen)](https://github.com/ai-screams/Azimuth/pulls)
[![Stars](https://img.shields.io/github/stars/ai-screams/Azimuth?style=flat&color=1a2a4a)](https://github.com/ai-screams/Azimuth/stargazers)
[![Ko-fi](https://img.shields.io/badge/Ko--fi-support-FF5E5B?logo=kofi&logoColor=white)](https://ko-fi.com/pignuante)

Azimuth is a keyboard-driven window manager for macOS, built with Swift and AppKit. It lives in the menu bar and lets you place, resize, move, and throw the focused window across your screens with predictable shortcuts — no mouse, no guesswork.

Website: [ai-scream.ai/Azimuth](https://ai-scream.ai/Azimuth/) · [Manual](https://ai-scream.ai/Azimuth/manual.html) · [한국어](https://ai-scream.ai/Azimuth/ko/)

Design principle: **predictability over clever inference.** Every command does exactly one well-defined thing, and effects compose. If you can get a result by combining simple commands, Azimuth doesn't add a separate "smart" feature for it.

## Highlights

- **Halves & snap-throw** — snap the window to a screen half; press again toward the same edge to throw it to the adjacent display.
- **Thirds & two-thirds** — left/center/right and top/middle/bottom, horizontally or vertically.
- **Maximize / center** — fill the work area or center at the current size.
- **Maximize with gaps** — fill the work area but leave a uniform inset on all sides (`⌃⌥⇧↩`).
- **Move (keep size)** — nudge the window one step in any direction, clamped to the work area.
- **Relative shrink** — shrink the window to **1/2** or **2/3** of its *current* size against a pinned edge (not the screen). Effects compose: 2/3 then 1/2 lands on 1/3.
- **Move to next display** — send the window to an adjacent monitor, preserving its shape and relative position.
- **Fixed-size windows too** — a window that can't be resized (e.g. some VPN clients) is placed at its own size: on the edge the target touches, or centered in the target area.
- **Multi-step undo** — step back through each window's recent frames: 5 by default, adjustable from 1 to 20.
- **Multi-monitor aware** — position-aware adjacent-display selection (the window goes to the monitor that lines up with where it currently is).
- **Two presets** — Standard (arrow keys) and Vim (HJKL), each fully customizable with conflict warnings.
- **Menu-bar popover** — click the menu bar icon for all 34 commands as tiles, the permission status and the last failure reason; right-click for the menu.
- **Command palette** — press `⌃⌥P`, type part of a command's name, and press Return. A dashed outline shows where the window will go first.
- **Shortcut cheat sheet** — hold a shortcut's modifier keys (such as `⌃⌥`) for a moment to see which key does what, and click a key to run it.
- **Guided first run** — a short guide on first launch and a practice window for Left 1/2, Maximize and Undo.
- **Installer cleanup** — after you install from the DMG, Azimuth offers once to eject the disk image and move it to the Trash.
- **Automatic updates** — Azimuth checks for new releases and updates in place (via Sparkle), or check on demand from the menu bar popover or Settings → About. Updates are Apple-notarized **and** EdDSA-signature verified.

## Requirements

- macOS 14 (Sonoma) or later. Use the newest macOS your Mac supports.
- **On older macOS**, use an earlier version (see [Older macOS](#older-macos)):

  | macOS | Version | Updates |
  | -- | -- | -- |
  | 14 and later | Latest (2.x) | Yes |
  | 13 | [1.7.7](https://github.com/ai-screams/Azimuth/releases/tag/v1.7.7) | None |
  | 10.13–12 | [1.7.2 Legacy](https://github.com/ai-screams/Azimuth/releases/tag/legacy-v1.7.2-4) | Critical and security fixes only |
- **Accessibility permission** (Azimuth controls other apps' windows through the Accessibility API).

## Privacy

Azimuth runs entirely on your Mac. It collects no data, has no telemetry or analytics, and makes no network connections other than checking for updates (Sparkle). The Accessibility permission is used solely to move and resize the windows of the app you're using.

## Install

### Download (recommended)

1. Download the latest `Azimuth-<version>.dmg` from the [Releases page](https://github.com/ai-screams/Azimuth/releases/latest).
2. Open the DMG and drag **Azimuth** into your **Applications** folder.
3. Launch it, then enable **Azimuth** in **System Settings → Privacy & Security → Accessibility**.

The build is Developer ID–signed and notarized, so it opens without Gatekeeper warnings.

### Older macOS

Every version, with its DMG and release notes, is on the [Releases page](https://github.com/ai-screams/Azimuth/releases).

**macOS 13 (Ventura):** download [`Azimuth-1.7.7.dmg`](https://github.com/ai-screams/Azimuth/releases/download/v1.7.7/Azimuth-1.7.7.dmg)
([release notes](https://github.com/ai-screams/Azimuth/releases/tag/v1.7.7)) and install it the same way. 1.7.7 is the
last version for macOS 13 and gets no further updates; after you upgrade the Mac to macOS 14 or later, its next update
check moves it to the newest version.

**macOS 10.13–12 (legacy build):** download [`Azimuth-1.7.2-legacy-4.dmg`](https://github.com/ai-screams/Azimuth/releases/download/legacy-v1.7.2-4/Azimuth-1.7.2-legacy-4.dmg) (release notes: [legacy release](https://github.com/ai-screams/Azimuth/releases/tag/legacy-v1.7.2-4)) and install it the same way
(on these versions the setting lives in **System Preferences → Security & Privacy → Privacy → Accessibility**).

- **Same core features, no new ones.** Window commands, shortcuts, the menu and undo all work, as do most settings;
  new features ship only in the regular version. Launch at login needs macOS 13, and failure notifications need 10.15.
- **Updates itself, then moves on.** It checks its own update feed; after you upgrade the Mac, its next update check
  moves it to the newest version that macOS can run (1.7.7 on macOS 13, the latest on 14 or later).
- **Tested** on a real Mac with macOS 10.13.6 (a 2009 MacBook) and in macOS 12 and 13 virtual machines, including the
  switch to the regular version on 13. macOS 10.14–11 have not been tested on real hardware.
- These macOS versions no longer receive Apple security updates — upgrade macOS if your Mac can.

### Homebrew

```bash
brew install --cask ai-screams/tap/azimuth
```

Then enable **Azimuth** in **System Settings → Privacy & Security → Accessibility**. Updates are handled in-app (Sparkle), so `brew upgrade` won't fight the built-in updater.

### Build from source

```bash
git clone https://github.com/ai-screams/Azimuth
cd Azimuth
make run
```

`make run` builds and launches a properly **code-signed** build (Apple Development identity), which keeps your Accessibility grant stable across rebuilds. `make build` is ad-hoc signed (compile/CI checks only) and not for daily use.

### Grant Accessibility permission

On first launch, open **System Settings → Privacy & Security → Accessibility** and enable **Azimuth**. The menu bar popover and Settings → General both show the current permission state and a shortcut to the right settings pane.

## Uninstall

Azimuth has no installer, so removing it is just a few steps:

1. Quit Azimuth, then drag it from **Applications** to the Trash.
2. Remove its Accessibility entry: **System Settings → Privacy & Security → Accessibility** → select **Azimuth** → click **−**. macOS keeps this entry even after an app is deleted, and no app can remove its own entry through the system — so this step is manual (the same is true for every app that uses Accessibility).
3. *(Optional)* delete its preferences: `defaults delete com.aiscream.Azimuth`

If you enabled **Launch at login**, turn it back off in Azimuth's Settings *before* deleting the app. macOS
keeps an `SMAppService` registration after the bundle is gone — by design, so it survives a reinstall — and an
app cannot unregister itself once it is in the Trash. If you already deleted it, remove the leftover entry in
**System Settings → General → Login Items**.

## Shortcuts

Azimuth separates command groups by modifier layer:

| Layer | Purpose |
|-------|---------|
| `⌃⌥` (Control+Option) | Halves (snap/throw) · Maximize · Center · Undo · Thirds & two-thirds (number keys) |
| `⌃⌥⌘` | **Move** (keep current size) |
| `⌃⌥⇧` | **Relative shrink** — ½ on arrows, ⅔ on `M , . /` |
| `⌃⌥⌘⇧` | **Move to next display** |

### Standard preset (default)

| Group | Command | Shortcut |
|-------|---------|----------|
| Halves (snap + throw) | Left / Right | `⌃⌥←` / `⌃⌥→` |
| | Top / Bottom | `⌃⌥↑` / `⌃⌥↓` |
| Maximize · Undo · Center | Maximize | `⌃⌥↩` (Return) |
| Maximize · Undo · Center | Maximize with gaps | `⌃⌥⇧↩` (Return) |
| | Undo | `⌃⌥⌫` (Delete) |
| | Center | `⌃⌥C` |
| Thirds (1/3) | Horizontal left·center·right | `⌃⌥1` / `⌃⌥2` / `⌃⌥3` |
| | Vertical top·middle·bottom | `⌃⌥4` / `⌃⌥5` / `⌃⌥6` |
| Two-thirds (2/3) | Horizontal left·right | `⌃⌥7` / `⌃⌥8` |
| | Vertical top·bottom | `⌃⌥9` / `⌃⌥0` |
| Move (keep size) | Left·Right·Up·Down | `⌃⌥⌘←` / `→` / `↑` / `↓` |
| Relative shrink (½) | Left·Right·Up·Down | `⌃⌥⇧←` / `→` / `↑` / `↓` |
| Relative shrink (⅔) | Left·Down·Up·Right | `⌃⌥⇧ M , . /` |
| Move to next display | Left·Right·Up·Down | `⌃⌥⌘⇧←` / `→` / `↑` / `↓` |

### Vim preset

Only the directional commands and Undo change keys; everything else (Maximize, Center, numbers) matches Standard.

| Difference | Mapping |
|------------|---------|
| Direction | `H` = left, `L` = right, `K` = up, `J` = down |
| Undo | `U` |

Example: `⌃⌥H` (left half) · `⌃⌥⌘K` (move up) · `⌃⌥⇧J` (shrink to bottom half) · `⌃⌥⌘⇧L` (move to right display) · `⌃⌥U` (undo).

> If registering a combination fails — because another app or macOS already holds it, or because the hotkey
> system could not start — the Settings window marks that row **"In use by system."** Some combinations macOS
> reserves register successfully and are simply swallowed before they reach Azimuth; those show no badge and
> the shortcut just does nothing. Either way, every shortcut can be remapped in Settings.

## Command behavior

- **Maximize** — fills the work area (visible area minus menu bar and Dock).
- **Maximize with gaps** — like Maximize, but leaves a uniform 12pt inset on all four sides so the window doesn't touch the screen edges. Falls back to a plain maximize if the work area is too small for the gap.
- **Thirds / two-thirds** — axis-independent: horizontal commands change only x/width, vertical only y/height, so they compose (e.g. horizontal-third then vertical-third → a corner cell).
- **Halves + throw** — if the window isn't already in that half, it snaps there. If it *is*, Azimuth throws it to the adjacent display in that direction and places it in the opposite half (throwing right lands it in the target's left half). No adjacent display → it stays put.
- **Move** — keeps the current size and nudges the window by its own width/height, clamping at the work-area edge. It never resizes or changes display; repeated presses push it to the edge. A window that already sits off-screen past an edge is recovered into the work area, so a directional Move can pull it back onto the screen rather than push it further out.
- **Center** — keeps size, centers in the work area.
- **Relative shrink (½ / ⅔)** — based on the *current window*, not the screen: pins the chosen edge and shrinks toward it. Arrow keys shrink to ½; `M , . /` shrink to ⅔ (M=left, ,=down, .=up, /=right). Effects compose: ⅔ then ½ lands on ⅓.
- **Move to next display** — preserves shape and relative position: a centered window stays centered even at a different resolution. It keeps its exact pixel size if it fits the target work area; if it doesn't, both axes shrink by the same factor, so the aspect ratio never changes. No adjacent display → stays put.
- **Fixed-size windows** — a standard window or dialog that can be moved but not resized (its green zoom button is greyed out) keeps its size, and placement commands only move it: it hugs the work-area edge the target touches and is centered within the target on the other axis (Left ½ → left edge, vertically centered; Maximize → centered on the screen). Pressing the same direction again still throws it to the adjacent display. Relative shrink still fails with "This window can't be resized".
- **Undo** — restores the window's previous frame; press again to keep stepping back. Each window keeps its own history, 5 steps by default (Settings → Advanced → Undo, 1–20), for up to 64 recently used windows (1–256). Lowering either limit trims the oldest history on the next window command or Undo. Undo itself is not recorded, so there is no redo. Display reconfiguration discards undo history.
- **Failure feedback** — a beep on failure (toggleable in Settings) plus a log entry, and the reason is shown in the menu bar popover (and the right-click menu). You can also opt in to a notification on failure. Transient failures during Space switches or animations are skipped silently. Two cases differ: if the command failed for lack of Accessibility permission, Azimuth opens the Settings window for you (once per launch), and if the target app took too long to answer, the reason reads "The app is taking too long to respond" — how long Azimuth waits is set in Settings → Advanced.

> Note: apps with size increments (e.g. Terminal) may leave a sub-row gap when snapped to a half/maximize, because they round down to their character grid. The work area excludes the menu bar and Dock, so a gap at those edges is expected.

## Settings

Open Settings from the menu bar popover or with `⌘,`. It has four panes:

- **General** — permission status, launch at login, hide the menu bar icon, failure sound and notification, the cheat
  sheet (on/off and how long to hold: 0.5, 0.8 or 1.2 seconds), and the practice window.
- **Shortcuts** — switch preset (Standard / Vim); the command palette shortcut (default `⌃⌥P`, can be turned off);
  record custom shortcuts per command, with conflict warnings and per-command Reset; enable/disable command groups or
  unbind individual commands. Groups start collapsed; expand one with its disclosure triangle, or type in the search
  field to expand matches automatically.
- **Advanced** — how many undo steps each window keeps (1–20, default 5) and how many windows keep a history (1–256,
  default 64); and how long to wait for an unresponsive app before giving up: Quick (0.25s), Balanced (0.5s, default) or Patient (1s). Shorter keeps Azimuth's own menus responsive when an app hangs; longer gives a slow app more time to answer. Leave it alone unless commands fail on apps that are merely slow.
- **About** — version, links, and automatic updates via Sparkle (Check for Updates…, also in the menu bar popover and
  the App menu).

If the menu bar icon is hidden, relaunching Azimuth reopens the Settings window so you always have a way back in.

## Roadmap

| Stage | Theme |
|-------|-------|
| Stable | Stabilization across representative apps — shipped |
| Next | Anchor placement: snap/size the window relative to another window (same display) |
| Later | Workspaces: per-app default positions, named scene save/restore |
| Future | Automation: URL scheme, Shortcuts action, per-app rules |

## Development

Azimuth uses:

- `SwiftLint` for linting
- `SwiftFormat` for formatting
- `.editorconfig` for basic editor consistency

Install the tools with Homebrew:

```bash
brew install swiftlint swiftformat gitleaks
```

Common `make` targets, run from the project root:

```bash
make run      # build a signed app and launch it (use this to actually run Azimuth)
make build    # compile-only verification (ad-hoc signed; CI/compile checks only)
make test     # run the pure-logic command-engine tests (swiftc)
make coverage # the same tests plus a line-coverage gate on the pure-logic layer (what CI runs)
make lint     # SwiftLint (strict)
make format   # SwiftFormat
make secrets  # gitleaks secret scan
make sparkle-adapter-check  # confirm the update-window adapter still matches what Sparkle looks up
```

Xcode also runs `SwiftLint` during builds when it is installed locally. If `SwiftLint` is missing, the build shows a warning instead of failing.

### Git hooks

Install the local Git hooks once:

```bash
make install-hooks
```

The `pre-commit` hook runs `SwiftFormat --lint` and `SwiftLint --strict`.

### CI

GitHub Actions runs on pushes to `main` and on pull requests: the same lint checks, a macOS `xcodebuild` build, the pure-logic tests with their coverage gate, the Sparkle adapter check, and tests for the release scripts. It also runs `gitleaks` secret scanning and uploads a SARIF report to GitHub code scanning. CodeQL analysis runs in a separate workflow on pushes to `main` and weekly, not on pull requests.

## Support

Azimuth is free and open source — no paywall, no ads, no telemetry — and it always will be. If it earns a place in your workflow, you can chip in to fund its development:

<p>
  <a href="https://ko-fi.com/pignuante">
    <img src="https://img.shields.io/badge/Support%20on-Ko--fi-FF5E5B?style=for-the-badge&logo=kofi&logoColor=white" alt="Support on Ko-fi" height="40">
  </a>
  &nbsp;
  <a href="https://github.com/sponsors/ai-screams">
    <img src="https://img.shields.io/badge/Sponsor-EA4AAA?style=for-the-badge&logo=githubsponsors&logoColor=white" alt="Sponsor on GitHub" height="40">
  </a>
</p>

- 💛 **Ko-fi** — a one-time tip or a **supporter license** · ♥ **GitHub Sponsors** — recurring support

A supporter license is simply a way to say thanks — it unlocks nothing, because every feature is already free for everyone. Entirely optional, always appreciated: there is no paywall and never will be.

## License

Apache License 2.0 — see [LICENSE](LICENSE) and [NOTICE](NOTICE).

Copyright 2026 AiScream. "Azimuth" and the project name/branding are not granted under the license (Apache-2.0 does not grant trademark rights).
