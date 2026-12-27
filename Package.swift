// swift-tools-version: 5.9
// Fallback build for Macs without full Xcode; see Scripts/bundle.sh.
// The Xcode project generated from project.yml is the primary build.
import PackageDescription

let package = Package(
    name: "Pluck",
    platforms: [.macOS(.v14)],
    dependencies: [.package(path: "PluckCore")],
    targets: [
        .executableTarget(
            name: "Pluck",
            dependencies: ["PluckCore"],
            path: "Pluck",
            exclude: ["Resources"]
        )
    ]
)
