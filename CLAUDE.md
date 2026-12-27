# Pluck: project rules

Extracted from `PROMPT.md` (sections 1, 2, 6 and 7, verbatim). `PROMPT.md` is the full brief: feature IDs (section 3), architecture (4), color engine (5), packaging (8) and milestones (9). Work one milestone at a time.

Without full Xcode, use `Scripts/test.sh` and `Scripts/bundle.sh` in place of the `swift test` and `xcodebuild` commands below.

Follow `CONTRIBUTING.md`: each milestone is one issue, one `<type>/<issue>-<description>` branch and one pull request with `Closes #N`. Titles and commits are plain imperative sentences; this replaces the `feat(mN):` format in `PROMPT.md`.

---

## 1. Ground rules

1. **Original work only.** Pluck matches the *feature set* of commercial color pickers such as Sip, but it is its own product. Never use another app's name, icon, artwork, screenshots, marketing copy, or proprietary file formats. Do not inspect or extract anything from apps installed on this Mac.
2. **Open source (MIT).** No license keys, trials, activation, telemetry, or accounts.
3. **Ask before** adding a dependency not listed here, anything that needs a paid Apple Developer account, or any change to the scope in section 3.
4. **No silent stubs.** If a feature cannot be finished, leave it visibly disabled in the UI with a `// TODO(Mx):` comment, and list it in the milestone report.
5. First action in milestone 0: create `CLAUDE.md` containing sections 1, 2, 6 and 7 of this file, so the rules load in every session.

---

## 2. Tech stack

| Area | Decision |
|---|---|
| Language | Swift (latest installed toolchain, Swift 5 language mode) |
| Minimum OS | macOS 14 Sonoma |
| UI | SwiftUI first. AppKit for: status item, picker overlay, dock panel, drag sources, color-space work |
| State | `@Observable` models, injected with `.environment` |
| Project | `PluckCore` local Swift package (pure Foundation + CoreGraphics types only, **no AppKit/SwiftUI**) and a `Pluck` app target generated with **XcodeGen** (`project.yml`). Check `xcodebuild -version` first. If only Command Line Tools are installed, tell me and fall back to a SwiftPM executable plus `Scripts/bundle.sh` that assembles `Pluck.app` |
| Dependencies | `sindresorhus/KeyboardShortcuts` (customizable global shortcuts). Nothing else without asking |
| App type | Menu bar agent (`LSUIElement = true`). Switch to `.regular` activation policy while the main window or Preferences is open, back to `.accessory` when closed |
| Sandbox | Off (direct distribution). Hardened runtime on |
| Bundle id | `io.matrixlab.pluck` (placeholder, one constant) |
| Signing | Use a stable local signing identity for debug builds (Apple Development if present, otherwise a self-signed "Pluck Dev" cert). Ad-hoc signing changes the code hash every build and resets the Screen Recording grant |
| Storage | JSON in `~/Library/Application Support/Pluck/`: `library.json`, `formats.json`, `Snapshots/`. Atomic writes, debounced 500 ms. Settings in `UserDefaults` |
| Permissions | Screen Recording (custom picker). Automation / Apple Events (send to app). Every permission has a plain-language explainer sheet shown *before* the system prompt, and a working fallback when denied |

Commands that must always work from the repo root:

```bash
xcodegen generate
xcodebuild -scheme Pluck -configuration Debug build
swift test --package-path PluckCore
```


## 6. UI rules

### 6.1 Mockup-first rule
For **every** screen: build the SwiftUI view against `Mock/SampleData.swift` first, with no services wired. Support a launch argument `--mock <screen>` (`popover`, `palette`, `main`, `panel`, `contrast`, `dock`, `loupe`, `prefs-<tab>`) that opens only that screen with sample data. After building a screen, launch it with `--mock`, capture it with `screencapture -l <windowid>` in light and dark mode, save to `docs/mockups/`, and compare against the wireframe below. Only then wire real data. Sample data must include: white, black, a 50% alpha color, a very long name, an empty palette, a locked palette, a palette with 200 colors.

### 6.2 Design language
- Looks like a first-party macOS utility. System materials (`.regularMaterial` popover and dock), system accent color, SF Pro for UI, **SF Mono for every color value**.
- Spacing on a 4 pt grid: 4, 8, 12, 16, 24. Corner radii: swatch 6, card 10, panel 12.
- Icons: SF Symbols only (`eyedropper`, `circle.lefthalf.filled`, `plus.square.on.square`, `slider.horizontal.3`, `eye`, `gearshape`, `macwindow`, `lock`, `ellipsis`). The app icon is original: a single abstract droplet-on-swatch mark, placeholder generated in code until a real icon exists.
- Full light and dark support. No hard-coded grays; use semantic colors.
- Animations <= 200 ms, spring for drag/snap, all disabled under Reduce Motion.

### 6.3 Swatch rules (the core component)
- Rounded rectangle, 0.5 pt inner border at 12% of the label color so white and black swatches stay visible on any background.
- Colors with alpha draw over a checkerboard.
- Sizes: 24 (dock, compact), 32 (popover), 44 (main grid). Minimum hit target 24 x 24.
- Hover: lift 1 pt + show the value in the current format in a tooltip-style chip.
- Click = copy in resolved format; show a checkmark overlay for 600 ms. Double-click = open in Color Panel. Right-click = context menu (Copy as >, Send to >, Edit, Duplicate, Move to >, Delete).
- Selection ring: 2 pt accent color with 2 pt gap. Shift / Cmd multi-select in the main window.
- When a vision simulation is active, the swatch shows the simulated color, with the true color as a small corner triangle.

### 6.4 Behavior rules
- Every destructive action is undoable (`UndoManager`), so no confirmation alerts except Reset and Delete Palette with more than 20 colors.
- Locked palettes: all edit affordances hidden, lock glyph on the row, drops rejected with a shake.
- Empty states always say what to do next ("Press Ctrl Opt Cmd P to pick your first color").
- The popover never resizes while open. Lists scroll; the toolbar and bottom bar stay fixed.
- Full keyboard access: arrows move between swatches, Return copies, Space opens the Color Panel, Delete removes, Cmd-Z undoes.
- VoiceOver label for a swatch: "name, value in current format, palette name". The verdict in the Contrast Checker is announced on change.
- All user-facing strings in `Localizable.xcstrings`. Sentence case everywhere.

### 6.5 Wireframes

**Popover (320 x 480, fixed)**
```
┌──────────────────────────────────────────┐
│ [◉ Pick] [◐ Contrast] [＋ Palette] [▤ Panel]   CSS Hex ▾ │  toolbar 44
├──────────────────────────────────────────┤
│ Color History                        ••• │
│ ■ ■ ■ ■ ■ ■ ■ ■                          │  1 row of 32 pt swatches
├──────────────────────────────────────────┤
│ ✓ Brand                    12 colors  ›  │  active palette = checkmark
│   ■ ■ ■ ■ ■ ■ ■ ■                        │
│   Dashboard UI     🔒       8 colors  ›  │
│   ■ ■ ■ ■ ■ ■ ■ ■                        │
│   …scrolls…                              │
├──────────────────────────────────────────┤
│ ⚙︎   👁 Normal ▾                 ▢ Window   ⏻ │  bottom bar 36
└──────────────────────────────────────────┘
```

**Palette drill-in (same popover)**
```
┌──────────────────────────────────────────┐
│ ‹ Brand                     Sort ▾   ••• │
│ "Marketing site colors, 2026 refresh"    │  description, 2 lines max
├──────────────────────────────────────────┤
│ ■ ■ ■ ■ ■ ■ ■ ■                          │
│ ▾ Neutrals (group)                       │
│ ■ ■ ■ ■ ■                                │
│ ▾ Accents (group)                        │
│ ■ ■ ■                                    │
└──────────────────────────────────────────┘
```

**Main window (min 860 x 540)**
```
┌───────────────┬───────────────────────────────────┬──────────────────┐
│ ◉ ◐ ＋ ▤       │  Brand          CSS Hex ▾    🔍    │  Color Panel     │
├───────────────┼───────────────────────────────────┤ ┌──────────────┐ │
│ History       │ ■ ■ ■ ■ ■ ■ ■ ■ ■ ■               │ │  S/B square  │ │
│ PALETTES      │ ■ ■                               │ └──────────────┘ │
│ ✓ Brand       │ Neutrals                          │ Hue  ━━━━●━━━    │
│   Dashboard 🔒│ ■ ■ ■ ■ ■                         │ Alpha ━━━━━━━●   │
│   Client X    │ Accents                           │ HEX  #3B82F6     │
│ TOOLS         │ ■ ■ ■                             │ RGB  59 130 246  │
│ ◐ Contrast    │                                   │ HSB  217 76 96   │
│               │                                   │ HSL  217 91 60   │
│               │                                   │ Name  Sky        │
│               │                                   │ Note  …          │
├───────────────┴───────────────────────────────────┴──────────────────┤
│ 👁 Normal ▾                                   12 colors · 2 groups   │
└──────────────────────────────────────────────────────────────────────┘
 sidebar 200            grid, 44 pt swatches               inspector 260
```

**Contrast Checker (sheet / window 520 x 420)**
```
┌──────────────────────────────────────────────────┐
│  Text  ■ #3B82F6 [pick]   ⇄   Background ■ #FFFFFF [pick] │
├──────────────────────────────────────────────────┤
│  ┌────────────────────────────────────────────┐  │
│  │  Heading sample                            │  │  live preview on
│  │  Body text sample, 14 pt regular.          │  │  the background color
│  └────────────────────────────────────────────┘  │
│        3.68            ✕ Fail                    │  ratio in 34 pt SF Mono
│   Large text: AA ✓   AAA ✕                       │
├──────────────────────────────────────────────────┤
│  [ Fix ]                      [ Save as palette ]│
└──────────────────────────────────────────────────┘
```

**Loupe (default 160 pt diameter, 11 x 11 pixel grid)**
```
        ╭───────────────╮
      ╱  ░░▒▒▓▓██▓▓▒▒░░   ╲
     │   ░░▒▒▓▓┌─┐▓▓▒▒░░   │      center pixel outlined in
     │   ░░▒▒▓▓└─┘▓▓▒▒░░   │      white + black (visible on any color)
      ╲  ░░▒▒▓▓██▓▓▒▒░░   ╱
        ╰───────────────╯
          ┌───────────┐
          │ ■ #3B82F6 │             value chip, SF Mono 12
          └───────────┘
 holding Cmd: ring of 4 mode buttons around the loupe
 (Single · Multiple · Contrast · Send to …)
```

**Color Dock (44 pt thick, snaps to any edge)**
```
 left / right edge            top / bottom edge
 ┌────┐                       ┌───────────────────────────────┐
 │ ⋮⋮ │ grip                  │ ⋮⋮  Brand ■ ■ ■ ■ │ UI ■ ■ ■ ■ │
 │ ■  │ palette 1             └───────────────────────────────┘
 │ ■  │
 │ ■  │                       hover a palette: ••• appears
 │ ── │ divider               (Edit · Remove · Lock · Delete)
 │ ■  │ palette 2
 └────┘
```

**Preferences (560 x 420, toolbar tabs)**
```
┌ General │ Appearance │ Formats │ Smart Formats │ Smart Profiles │ Dock │ Shortcuts │ Sync │ Snapshots │ About ┐
│  Smart Formats                                   [ ● Use Smart Formats ]  │
│  ┌──────────────────────────────────────────────────────────────────┐    │
│  │ [icon] Xcode                    SwiftUI Color ▾               🗑 │    │
│  │ [icon] Visual Studio Code       CSS Hex ▾                     🗑 │    │
│  └──────────────────────────────────────────────────────────────────┘    │
│  [ + ]                                           [ Reset Smart Formats ]  │
└───────────────────────────────────────────────────────────────────────────┘
```

---

## 7. Implementation notes

- **Picker capture**: on start, check `CGPreflightScreenCaptureAccess()`. Capture each display once with ScreenCaptureKit (`SCScreenshotManager`, excluding Pluck's own windows) at native pixel size, then show one borderless, transparent, key window per screen at `.screenSaver` level and draw the loupe from the frozen frame. Sample from the captured `CGImage` in backing pixels; convert from the capture color space to the profile resolved by Smart Profiles. Hide the system cursor while picking. Target < 150 ms from shortcut to loupe.
- **Known issue to avoid**: the system `NSColorSampler` has been reported to return wrong colors on macOS 26, which is why the custom loupe is the default and the system sampler is only the fallback.
- **Status item**: one `NSStatusItem` with a custom button view containing two hit areas. Popover is an `NSPopover` hosting SwiftUI (not `MenuBarExtra`, which cannot do split click zones).
- **Dock**: `NSPanel` with `[.nonactivatingPanel, .borderless]`, level `.statusBar`, `collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]`. Snap on mouse-up to the nearest edge of the screen under the panel center; remember edge + offset per display.
- **Dragging colors out**: `NSItemProvider` with `NSColor` plus the formatted string, so it works in design apps and text editors.
- **Frontmost app tracking**: observe `NSWorkspace.didActivateApplicationNotification` and remember the last non-Pluck app; Smart Formats uses that. For Smart Profiles, find the window under the cursor with `CGWindowListCopyWindowInfo` and map its owner PID to a bundle id.
- **Apple Events**: add `NSAppleEventsUsageDescription`. Adobe scripting lives behind `AppIntegration`; failures show a non-blocking toast, never an alert.
- **Sync**: `NSFileCoordinator` + `NSFilePresenter` on the library folder; merge with `PluckCore/Library/Merge.swift`.
- **Performance**: a palette of 2,000 colors must scroll at 60 fps (`LazyVGrid`, no per-swatch `GeometryReader`).

