// swift-tools-version:5.9
import PackageDescription

// Reads a Home Assistant (Lovelace) dashboard configuration into a typed model, and does nothing
// else: no drawing, no layout, no words, no server. What the model is for is up to whoever reads
// it. Foundation and Yams (for YAML) only, every platform.
//
// See README.md for how to use it.
let package = Package(
    name: "HADashboardKit",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HADashboardKit", targets: ["HADashboardKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", .upToNextMajor(from: "6.0.0")),
    ],
    targets: [
        .target(name: "HADashboardKit", dependencies: ["Yams"]),
        .testTarget(
            name: "HADashboardKitTests",
            dependencies: ["HADashboardKit"],
            // Read from where the tests are, next to the sources they are checked against.
            exclude: ["Fixtures"]
        ),
    ]
)
