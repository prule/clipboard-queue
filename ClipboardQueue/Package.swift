// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "ClipboardQueue",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "ClipboardQueue",
            path: "Sources/ClipboardQueue"
        ),
        // Swift Testing ships with the Command Line Tools, so `swift test`
        // needs no Xcode. Tests `@testable import` the executable target.
        .testTarget(
            name: "ClipboardQueueTests",
            dependencies: ["ClipboardQueue"],
            path: "Tests/ClipboardQueueTests"
        ),
    ]
)
