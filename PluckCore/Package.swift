// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PluckCore",
    platforms: [.macOS(.v14)],
    products: [.library(name: "PluckCore", targets: ["PluckCore"])],
    targets: [
        .target(name: "PluckCore"),
        .testTarget(name: "PluckCoreTests", dependencies: ["PluckCore"]),
    ]
)
