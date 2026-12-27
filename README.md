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

## Limits

- Pre-release: there is no download yet, and nothing can be picked yet.
- macOS only. There is no server, account or telemetry.
- Builds made with Command Line Tools leave out the asset and string catalogs.

## Contributing

Read [CONTRIBUTING.md](CONTRIBUTING.md) first: one issue, one branch, one pull request. Everyone is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md). Report security problems privately, as described in [SECURITY.md](SECURITY.md).

## License

[MIT](LICENSE)
