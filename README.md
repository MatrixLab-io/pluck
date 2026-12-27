# Pluck

*Pluck any color off your screen.*

A native macOS menu bar color tool: pick any color on screen, organize colors in palettes, copy them in any code format, check contrast, and keep favorite palettes docked at the screen edge.

**Status:** early development. The app currently launches as a menu bar icon with an empty popover.

## Build from source

Requires macOS 14 or later.

With Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen):

```bash
xcodegen generate
xcodebuild -scheme Pluck -configuration Debug build
swift test --package-path PluckCore
```

With Command Line Tools only:

```bash
Scripts/bundle.sh        # builds build/Pluck.app
Scripts/test.sh          # runs the PluckCore tests
open build/Pluck.app
```

Run `Scripts/setup-signing.sh` once to sign local builds with a stable identity. Otherwise macOS forgets the Screen Recording permission on every build.

## License

[MIT](LICENSE)
