# Pluck: build brief for Claude Code

You are building **Pluck**, a native macOS menu bar color tool: pick any color on screen, organize colors in palettes, copy them in any code format, check contrast, and keep favorite palettes docked at the screen edge.

Tagline: *Pluck any color off your screen.*

Read this whole file before writing code. Work **one milestone at a time** (section 9). At the end of each milestone: build, run tests, commit, then stop and report what was done and what to check by hand.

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

---

## 3. Feature scope (parity checklist)

Every item below ships. Each one has an ID used in the milestones.

### A. Menu bar
- A1. Status item with two click zones: **icon** starts the picker, **chevron** opens the Pluck menu (popover). Right-click anywhere also opens the menu.
- A2. Appearance options: condensed icon (icon only, click opens menu); fill the icon with the last picked color.
- A3. Popover layout: **toolbar** (Picker, Contrast Checker, New Palette, Color Panel), **palettes list** with Color History pinned on top, **bottom bar** (Preferences, Color Blindness mode, Main Window, Quit).
- A4. Selecting a palette drills into it (back button returns to the list).

### B. Picker
- B1. Custom circular loupe that follows the cursor, with a pixel grid and a highlighted center pixel. Shows the value in the current format under the loupe.
- B2. Samples at native backing-pixel resolution (Retina correct), works across multiple displays and over full-screen apps.
- B3. Keys while picking: arrows move 1 px, Shift+arrows 10 px; `+`/`-` change loupe diameter; `Option +`/`Option -` change zoom (grid size); two-finger scroll resizes, Option+scroll for finer steps; `Esc` cancels; click or `Return` picks.
- B4. Holding `Command` shows a mode ring: **Single**, **Multiple** (keep picking until Esc), **Contrast** (pick text then background, then open the Contrast Checker with both), **Send to app** (only when a supported app is installed, see M).
- B5. After a pick: add to Color History, add to the active palette if one is checked, copy to clipboard in the resolved format (see G), brief HUD confirmation.
- B6. Fallback: if Screen Recording is denied, use `NSColorSampler` and say so in Preferences > General.

### C. Color History
- C1. Always the first palette. Stores every pick in pick order. Cannot be deleted, renamed, or reordered. Can be cleared. Size limit configurable (default 200).

### D. Palettes
- D1. Unlimited colors per palette. **No duplicate colors inside one palette** (same sRGB 8-bit value + alpha).
- D2. One palette can be **active** (checkmark). Picks go to History and to the active palette.
- D3. Palette name + description. Color name + description.
- D4. **Groups (sub-palettes)**: select colors > Group creates a named group inside the palette; Ungroup reverses it. One nesting level in the UI, model supports recursion.
- D5. Sorting: manual, hue, lightness, name, date added. Sort applies in every view; manual drag still works afterward.
- D6. Drag to move colors within or between palettes; **Option-drag copies**. Drag palettes to reorder; Option-drag duplicates a palette.
- D7. Palette actions (`•••`): Edit, Duplicate, Export, Delete, Add to / Remove from Dock, Lock / Unlock (locked = read only), Delete Duplicated Colors, Merge selected palettes, Group / Ungroup, Clear (History only).
- D8. Export: Pluck Palette (`.pluckpalette`, JSON, re-importable), Adobe Swatch Exchange (`.ase`), Apple Color List (`.clr`), JSON, PDF swatch sheet, CSS custom properties, Xcode asset catalog (`.xcassets` color sets).
- D9. Import: `.pluckpalette`, `.ase`, `.clr`, JSON, and pasted text (extract every hex / rgb() / hsl() found).

### E. Color Panel (editor)
- E1. Saturation/brightness square, hue slider, opacity slider.
- E2. Editable models: HEX, RGB + alpha, HSB + alpha, HSL + alpha. All update live and stay in sync.
- E3. Name, description, actions: Export (copy in any format), Duplicate, Delete, New color from this, New palette from this.
- E4. Opens as a floating panel from the toolbar, the shortcut, or by double-clicking a swatch.

### F. Color formats
- F1. Built-in formats, grouped:
  - **CSS**: Hex, HSL, HSLA, RGB, RGBA, OKLCH, `color(display-p3 …)`
  - **Swift**: SwiftUI Color, NSColor RGB, NSColor HSB, UIColor RGB, UIColor HSB
  - **Objective-C**: NSColor RGB, NSColor HSB, UIColor RGB, UIColor HSB
  - **CGColor**: RGB, CMYK
  - **Android**: ARGB, RGB, XML
  - **Java**: RGB, RGBA
  - **.NET**: RGB, ARGB
  - **OpenGL**: RGB, RGBA
  - **Other**: Hex without `#`, Tailwind arbitrary value
- F2. Each format is a **template string** (section 5.5). Built-ins are data, not code.
- F3. Preferences > Formats: enable/disable, reorder, duplicate a built-in into a custom format, edit custom formats with live preview, add description, export/import custom formats (`.pluckformats` JSON), delete custom.
- F4. Current format switcher in the popover toolbar and main window toolbar.

### G. Smart Formats
- G1. Per-app format mapping. When on, the copy format is chosen from the app that was frontmost when the pick started; otherwise the current format is used.
- G2. Preferences > Smart Formats: toggle, `+` add app (app chooser), format dropdown per app, trash per row, Reset.
- G3. Defaults: Xcode > SwiftUI Color; VS Code, Cursor, Nova, JetBrains IDEs, Sublime Text > CSS Hex; Sketch, Figma > CSS Hex; Android Studio > Android XML.

### H. Smart Profiles
- H1. Per-app color profile used to interpret picked pixels: **sRGB IEC61966-2.1**, **Display P3**, **Generic RGB**. Chosen from the app that owns the window under the cursor.
- H2. Preferences > Smart Profiles: toggle, app list with profile dropdown, trash, Reset, plus a default profile (sRGB).
- H3. Defaults: browsers > sRGB; Xcode > Display P3.

### I. Color blindness simulation
- I1. Modes: Normal, Protanopia, Deuteranopia, Tritanopia, Achromatopsia.
- I2. Control lives in the bottom bar of both the popover and the main window.
- I3. Transforms how swatches and the picker loupe are **displayed**, in real time. Never changes stored values or copied output. A visible badge shows when a mode is active.

### J. Contrast Checker
- J1. Text color + background color, each editable by hex field, sliders, picker, or dropping a swatch.
- J2. Live ratio to two decimals with a verdict: **AAA** >= 7.00, **AA** 4.50 to 6.99, **Fail** < 4.50. Secondary line for large text (AA >= 3.00, AAA >= 4.50).
- J3. Live preview: sample heading + body text on the background.
- J4. **Fix**: adjusts the text color (minimum lightness change in OKLCH, hue and chroma kept where possible) to reach 4.50; if unreachable, adjusts the background too.
- J5. Swap button. **Save as palette** stores the pair as a new palette.
- J6. Opens from the toolbar, shortcut, picker Contrast mode, and URL scheme.

### K. Color Dock
- K1. Floating always-on-top strip at a screen edge. Shows only palettes added via "Add to Dock".
- K2. Drag to move; on release it **snaps to the nearest screen edge** (any display). Vertical layout on left/right, horizontal on top/bottom.
- K3. Drag it to the center of the screen to hide it. Show again from Preferences > Dock or the shortcut.
- K4. Click a color: make it the current color and copy it. Drag a color out into other apps (provides color + formatted string).
- K5. Hover a palette's `•••`: Edit, Remove from Dock, Lock / Unlock, Delete.

### L. Global shortcuts (customizable, with Reset)
| Action | Default |
|---|---|
| Open Picker | `Ctrl Opt Cmd P` |
| Open Contrast Checker | `Ctrl Opt Cmd O` |
| Open Pluck menu | `Ctrl Opt Cmd M` |
| Open Main Window | `Shift Ctrl Opt Cmd M` |
| Open Color Panel | `Ctrl Opt Cmd C` |
| Show / Hide Dock | `Ctrl Opt Cmd D` |
| Get primary (foreground) color from design app | `Ctrl Opt Cmd F` |
| Get secondary (background) color from design app | `Ctrl Opt Cmd B` |

### M. App integrations
- M1. **Send to app** from the picker and from any swatch's context menu. Targets: Photoshop, Illustrator, InDesign (Apple Events: set foreground / fill color), Sketch, Nova, VS Code, Xcode (activate the app and paste the formatted value).
- M2. **Get primary / secondary color** reads the foreground / background color from the running Adobe app and adds it to History.
- M3. One `AppIntegration` protocol, one type per app, detected by bundle id. Hidden when the app is not installed.

### N. Snapshots
- N1. Backups of the whole library. Automatic schedule: Never, Every minute, Hourly, Daily. Manual "Snapshot now".
- N2. Preferences > Snapshots lists each with creation time and size; Restore, Export, Delete per row; Reset Snapshots deletes all. Keep the newest 50.

### O. URL scheme `pluck://`
- `pluck://picker`
- `pluck://contrast`, `pluck://contrast/hex/{c1},{c2}`, `pluck://contrast/rgba/{r-g-b-a},{r-g-b-a}`
- `pluck://settings` and `pluck://settings/{tab}` with tab in: general, appearance, formats, smart-formats, smart-profiles, dock, shortcuts, sync, snapshots, about
- `pluck://color/{hex|rgba}/{name}/{value}` adds a color to History
- `pluck://palette/{hex|rgba}/{name}/{name-value,name-value,…}` adds a palette

### P. Preferences window
Tabs: General, Appearance, Formats, Smart Formats, Smart Profiles, Dock, Shortcuts, Sync, Snapshots, About. Includes launch at login (`SMAppService`).

### Q. Sync and sharing (file based, no server)
- Q1. Preferences > Sync: choose a **library folder** (iCloud Drive, Dropbox, a Git repo, a shared network folder). Pluck stores the library there, watches it, and merges external changes (per-item `updatedAt`, last writer wins, deletions as tombstones).
- Q2. Team sharing = everyone points at the same shared folder. Shared custom formats travel in the same folder.
- Q3. Share a single palette as a `.pluckpalette` file or a `pluck://palette/…` link.

### R. Main window
- R1. Sidebar: History, palettes (with groups), Contrast Checker. Detail: swatch grid or list for the selection. Inspector: the Color Panel for the selected color.
- R2. Toolbar: Picker, Contrast Checker, New Palette, Color Panel, format switcher, search. Bottom bar: Color Blindness mode, counts.
- R3. Everything possible in the popover is possible here, plus multi-select, merge, group, import/export.

---

## 4. Architecture

```
Pluck/
├─ PROMPT.md  CLAUDE.md  README.md  LICENSE  project.yml  .gitignore
├─ PluckCore/                     # Swift package, no AppKit
│  ├─ Package.swift
│  ├─ Sources/PluckCore/
│  │  ├─ Color/        RGBA.swift  ColorSpaces.swift  HSL.swift  HSB.swift  OKLCH.swift  CMYK.swift
│  │  ├─ Access/       Contrast.swift  ContrastFix.swift  VisionSimulation.swift
│  │  ├─ Formats/      FormatTemplate.swift  BuiltInFormats.swift  ColorParser.swift
│  │  ├─ Library/      Models.swift  Library.swift  Merge.swift  Sorting.swift
│  │  ├─ IO/           PluckPaletteCodec.swift  ASECodec.swift  JSONCodec.swift  CSSExport.swift
│  │  └─ URLScheme/    PluckURL.swift
│  └─ Tests/PluckCoreTests/
├─ Pluck/                         # app target
│  ├─ App/            PluckApp.swift  AppDelegate.swift  AppState.swift
│  ├─ MenuBar/        StatusItemController.swift  PopoverRootView.swift
│  ├─ Picker/         PickerController.swift  ScreenCapture.swift  LoupeView.swift  ModeRing.swift  SystemSamplerFallback.swift
│  ├─ Palettes/       PaletteListView.swift  PaletteDetailView.swift  SwatchView.swift  DragDrop.swift
│  ├─ Editor/         ColorPanelController.swift  ColorPanelView.swift  SBSquare.swift  Sliders.swift
│  ├─ Contrast/       ContrastCheckerView.swift
│  ├─ Dock/           DockPanelController.swift  DockView.swift
│  ├─ MainWindow/     MainWindowView.swift  Sidebar.swift
│  ├─ Preferences/    one file per tab
│  ├─ Services/       LibraryStore.swift  SnapshotService.swift  SyncService.swift  SmartFormatService.swift
│  │                  SmartProfileService.swift  Shortcuts.swift  Clipboard.swift  Permissions.swift
│  ├─ Integrations/   AppIntegration.swift  Adobe.swift  Editors.swift
│  ├─ Export/         CLRCodec.swift  PDFExport.swift  XCAssetsExport.swift
│  ├─ DesignSystem/   Tokens.swift  Components.swift
│  ├─ Mock/           SampleData.swift  MockLauncher.swift
│  └─ Resources/      Assets.xcassets  Info.plist  Localizable.xcstrings
├─ Scripts/           bundle.sh  make-dmg.sh
└─ .github/workflows/ci.yml
```

Rules: views never touch files or `UserDefaults` directly, only services. `PluckCore` owns all math, parsing, formatting, models and codecs, and is the only place those are tested.

---

## 5. Color engine spec (`PluckCore`)

### 5.1 Model
`RGBA` = four `Double`s 0...1 in **sRGB (gamma encoded)** plus the name of the profile it was picked in. Stored colors are always converted to sRGB for formats; the original Display P3 components are kept alongside when the source was P3.

```swift
struct ColorItem   { id: UUID; name: String; note: String; color: RGBA; createdAt; updatedAt }
struct ColorGroup  { id: UUID; name: String; note: String; items: [ColorItem] }
struct Palette     { id: UUID; name: String; note: String; items: [ColorItem]; groups: [ColorGroup];
                     isLocked: Bool; inDock: Bool; sort: SortMode; createdAt; updatedAt }
struct Library     { version: Int; history: [ColorItem]; palettes: [Palette]; activePaletteID: UUID?; tombstones: [UUID: Date] }
```

### 5.2 Conversions
- sRGB transfer: `lin = c <= 0.04045 ? c/12.92 : ((c+0.055)/1.055)^2.4`, inverse `c = lin <= 0.0031308 ? 12.92*lin : 1.055*lin^(1/2.4) - 0.055`.
- HSL, HSB: standard formulas on gamma-encoded sRGB. CMYK: naive `k = 1 - max(r,g,b)`.
- OKLab from **linear** sRGB:

```
l = 0.4122214708 r + 0.5363325363 g + 0.0514459929 b
m = 0.2119034982 r + 0.6806995451 g + 0.1073969566 b
s = 0.0883024619 r + 0.2817188376 g + 0.6299787005 b
l', m', s' = cube roots
L = 0.2104542553 l' + 0.7936177850 m' - 0.0040720468 s'
a = 1.9779984951 l' - 2.4285922050 m' + 0.4505937099 s'
b = 0.0259040371 l' + 0.7827717662 m' - 0.8086757660 s'
C = hypot(a, b)   h = atan2(b, a) in degrees, 0..<360
```

### 5.3 Contrast
Relative luminance `Y = 0.2126 R + 0.7152 G + 0.0722 B` on linear values. Ratio `(Yhi + 0.05) / (Ylo + 0.05)`. Colors with alpha are composited over the background first.

### 5.4 Vision simulation
Apply in **linear** sRGB, clamp, re-encode. Matrices (rows, severity 1.0):

```
Protanopia     0.152286  1.052583 -0.204868
               0.114503  0.786281  0.099216
              -0.003882 -0.048116  1.051998
Deuteranopia   0.367322  0.860646 -0.227968
               0.280085  0.672501  0.047413
              -0.011820  0.042940  0.968881
Tritanopia     1.255528 -0.076749 -0.178779
              -0.078411  0.930809  0.147602
               0.004733  0.691367  0.303900
Achromatopsia  R = G = B = Y (luminance from 5.3)
```

### 5.5 Format templates
A format is `{ id, name, group, template, note, isBuiltIn, isEnabled }`. Tokens are `{channel:style}`:

- Channels: `r g b a` (sRGB), `h s l` (HSL), `hb sb vb` (HSB), `c m y k`, `okl okc okh`, `p3r p3g p3b`
- Styles: `255` integer 0-255, `100` integer percent, `360` integer degrees, `f1`...`f4` float 0-1 with that many decimals, `hex` / `HEX` two hex digits
- Literal braces are written `{{` and `}}`.

Examples of built-ins as data:

```
CSS Hex        #{r:HEX}{g:HEX}{b:HEX}
CSS RGBA       rgba({r:255}, {g:255}, {b:255}, {a:f2})
CSS HSL        hsl({h:360}, {s:100}%, {l:100}%)
CSS OKLCH      oklch({okl:f4} {okc:f4} {okh:f2})
SwiftUI Color  Color(red: {r:f3}, green: {g:f3}, blue: {b:f3})
Swift UIColor  UIColor(red: {r:f3}, green: {g:f3}, blue: {b:f3}, alpha: {a:f2})
Android ARGB   0x{a:HEX}{r:HEX}{g:HEX}{b:HEX}
Android XML    <color name="color">#{a:HEX}{r:HEX}{g:HEX}{b:HEX}</color>
```

`ColorParser` is the reverse: it recognizes hex (3, 4, 6, 8 digits, with or without `#`), `rgb()/rgba()`, `hsl()/hsla()`, and `oklch()` anywhere in a string.

### 5.6 Required test vectors (must pass)

| Input | Expected |
|---|---|
| `#3B82F6` CSS RGB | `rgb(59, 130, 246)` |
| `#3B82F6` CSS HSL | `hsl(217, 91%, 60%)` |
| `#3B82F6` HSB | 217, 76%, 96% |
| `#3B82F6` SwiftUI | `Color(red: 0.231, green: 0.510, blue: 0.965)` |
| `#3B82F6` OKLCH | L 0.6231, C 0.1880, h 259.81 |
| `#FF0000` OKLCH | L 0.6280, C 0.2577, h 29.23 |
| `#FFFFFF` OKLCH | L 1.0, C 0.0 |
| contrast `#000000` on `#FFFFFF` | 21.00 |
| contrast `#777777` on `#FFFFFF` | 4.48 (Fail) |
| contrast `#767676` on `#FFFFFF` | 4.54 (AA) |
| contrast `#3B82F6` on `#FFFFFF` | 3.68 (Fail) |
| Fix `#3B82F6` on `#FFFFFF` | result ratio >= 4.50, hue within 2 degrees of 259.81 |
| `#FF0000` as protanopia | `#6D5F00` |
| `#FF0000` as deuteranopia | `#A39000` |
| `#FF0000` as tritanopia | `#FF000F` |
| every matrix row | sums to 1.0 (white stays white) |

Also test: round trips (hex > model > hex for 1,000 random colors), duplicate detection, merge, sorting, tombstone sync merge, every codec (write then read), URL parsing for every route in O.

### 5.7 File formats
- **`.pluckpalette`**: JSON `{ "pluck": 1, "palette": Palette }`.
- **ASE** (big endian): `"ASEF"`, version `uint16 1, uint16 0`, block count `uint32`; blocks = type `uint16` (`0xC001` group start, `0xC002` group end, `0x0001` color) + length `uint32` + body. Color body: name length `uint16` (UTF-16 units including the null terminator), UTF-16BE name, 4-char model (`"RGB "`), three `float32`, color type `uint16` (2 = normal). Groups map to `ColorGroup`.
- **CLR**: `NSColorList` read/write (app target).
- **PDF**: one page per palette, swatch grid with name + hex + current format, drawn with Core Graphics.
- **xcassets**: one `.colorset` with `Contents.json` per color, sRGB or display-p3.

---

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

---

## 8. Open-source packaging

- `README.md`: what it is, screenshot, features, install (DMG + `brew install --cask` placeholder), build from source, permissions explained, keyboard shortcuts table, URL scheme, roadmap, contributing.
- `LICENSE` (MIT), `CONTRIBUTING.md`, `CHANGELOG.md`, `.gitignore` (Xcode, SwiftPM, `.DS_Store`, generated `.xcodeproj`).
- GitHub Actions on macOS: `swift test --package-path PluckCore`, `xcodegen generate`, `xcodebuild build`.
- `Scripts/make-dmg.sh`. Notarization is optional and documented; without it the README explains the first-launch right-click > Open step.

---

## 9. Milestones

Each milestone ends with: build passes with zero warnings, `swift test` green, mockup screenshots saved for any new screen, one commit (`feat(mN): …`), short report.

| # | Deliver | Done when |
|---|---|---|
| **M0** | Repo scaffold, `CLAUDE.md`, `project.yml`, empty `PluckCore`, app launches as a menu bar icon with an empty popover, CI file, LICENSE, README stub | Icon appears in the menu bar; all three commands in section 2 succeed |
| **M1** | `PluckCore`: color models, conversions, contrast + Fix, vision simulation, format templates + all built-ins, parser, library models, sorting, dedupe, merge | Every vector in 5.6 passes |
| **M2** | Design system + mock launcher; popover UI (A3, A4), swatch component, History, palettes list, format switcher, clipboard, `LibraryStore` persistence. Picking via `NSColorSampler` for now | Pick > appears in History > click copies in the chosen format > survives relaunch |
| **M3** | Custom picker: capture, loupe, keys, scroll resize, multi-display, mode ring (Single, Multiple, Contrast), permission flow, fallback (B1 to B6) | Pixel-exact pick on a Retina display and an external display; Esc always exits |
| **M4** | Palettes complete (D1 to D7), drag and drop with Option-copy, groups, lock, merge, undo; Color Panel (E); Main Window (R) | Every action in D7 works from both popover and main window |
| **M5** | Preferences shell (P) with General, Appearance (A2), Formats (F3), Smart Formats (G), Smart Profiles (H), launch at login | Picking with Xcode frontmost copies SwiftUI, with VS Code copies hex |
| **M6** | Contrast Checker (J) + vision simulation UI (I) in popover, main window and loupe | 5.6 contrast cases shown correctly; Fix + Save as palette work |
| **M7** | Color Dock (K) + Dock preferences | Snaps to all four edges on two displays; drag to center hides; drag a swatch into TextEdit inserts the value |
| **M8** | Global shortcuts (L) + Shortcuts tab with Reset; URL scheme (O); Snapshots (N) | Every route in O works via `open "pluck://…"`; restore a snapshot brings back a deleted palette |
| **M9** | Import / export (D8, D9): pluckpalette, ASE, CLR, JSON, PDF, CSS, xcassets, paste import | ASE round trip preserves names, groups and values; exported ASE opens in an Adobe app or validates against the 5.7 layout in tests |
| **M10** | App integrations (M1 to M3) + primary / secondary color shortcuts | Send to app works for every installed target; missing apps are hidden |
| **M11** | Folder sync and sharing (Q), Sync tab | Two library copies edited separately merge without loss |
| **M12** | Release prep (section 8): README with screenshots, DMG script, app icon, version 0.1.0 | Fresh clone builds and runs by following the README only |

---

## 10. Kickoff

Start now with **M0 only**. Before writing code, reply with: the Xcode / Swift / macOS versions found on this Mac, whether XcodeGen is installed, the signing identity you will use, and any conflict you see between this brief and the installed toolchain. Then proceed.
