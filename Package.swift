// swift-tools-version:5.9
import PackageDescription

// Home Assistant dashboards, from the configuration to the screen, one product per layer:
//
// - HADashboardKit reads a dashboard's configuration into a typed model, and does nothing else.
//   Foundation and Yams (for YAML) only, every platform.
// - HAEntityDisplayKit writes an entity's state and attributes as the frontend does.
// - HAFrontendStringsKit has the frontend's own strings, each by its key, in the user's language once
//   the host says where the translations are. Foundation only, every platform.
// - HADashboardStrategiesKit generates the dashboards the frontend generates (the home overview, an
//   area, the summaries).
// - HADashboardRuntimeKit holds what a dashboard runs on, without drawing it: the states, the rules of
//   each kind of entity, the server's answers.
// - HADashboardUIKit draws a dashboard with SwiftUI, and HADashboardPanelsKit the built-in pages beside
//   the dashboards (calendar, to-do lists, energy, history, logbook, map, settings pages).
// - HADashboardTVKit draws a dashboard on an Apple TV, for a remote instead of a finger.
// - HADashboardWatchKit draws a dashboard on an Apple Watch.
//
// Take only the layers you need: a product's dependencies are fetched only when it is used. See
// README.md.
let package = Package(
    name: "HADashboardKit",
    platforms: [
        .iOS("16.4"),
        .macOS(.v13),
        .tvOS(.v17),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HADashboardKit", targets: ["HADashboardKit"]),
        .library(name: "HAEntityDisplayKit", targets: ["HAEntityDisplayKit"]),
        .library(name: "HAFrontendStringsKit", targets: ["HAFrontendStringsKit"]),
        .library(name: "HADashboardStrategiesKit", targets: ["HADashboardStrategiesKit"]),
        .library(name: "HADashboardRuntimeKit", targets: ["HADashboardRuntimeKit"]),
        .library(name: "HADashboardUIKit", targets: ["HADashboardUIKit"]),
        .library(name: "HADashboardPanelsKit", targets: ["HADashboardPanelsKit"]),
        .library(name: "HADashboardTVKit", targets: ["HADashboardTVKit"]),
        .library(name: "HADashboardWatchKit", targets: ["HADashboardWatchKit"]),
    ],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", .upToNextMajor(from: "6.0.0")),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
        .package(url: "https://github.com/bgoncal/HAVocabularyKit.git", from: "0.2.0"),
        .package(url: "https://github.com/bgoncal/HAIconicKit.git", from: "0.2.0"),
        .package(url: "https://github.com/bgoncal/HADesignSystemKit.git", from: "0.15.1"),
        .package(url: "https://github.com/pointfreeco/swift-snapshot-testing", exact: "1.19.7"),
    ],
    targets: [
        .target(name: "HADashboardKit", dependencies: ["Yams"]),
        .testTarget(
            name: "HADashboardKitTests",
            dependencies: ["HADashboardKit"],
            // Read from where the tests are, next to the sources they are checked against.
            exclude: ["Fixtures"]
        ),

        .target(name: "HAEntityDisplayKit"),
        .testTarget(
            name: "HAEntityDisplayKitTests",
            dependencies: ["HAEntityDisplayKit", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]
        ),

        .target(name: "HAFrontendStringsKit"),
        .testTarget(name: "HAFrontendStringsKitTests", dependencies: ["HAFrontendStringsKit"]),

        .target(name: "HADashboardStrategiesKit", dependencies: ["HADashboardKit"]),
        .testTarget(
            name: "HADashboardStrategiesKitTests",
            dependencies: [
                "HADashboardStrategiesKit",
                "HADashboardKit",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            exclude: ["__Snapshots__"]
        ),

        .target(
            name: "HADashboardRuntimeKit",
            dependencies: [
                "HADashboardKit",
                "HADashboardStrategiesKit",
                "HAEntityDisplayKit",
                "HAFrontendStringsKit",
                "HAIconicKit",
                "HAVocabularyKit",
                .product(name: "HAKit", package: "HAKit"),
            ]
        ),
        .testTarget(
            name: "HADashboardRuntimeKitTests",
            dependencies: ["HADashboardRuntimeKit", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            // The fixtures are read from where the tests are.
            exclude: ["__Snapshots__", "DashboardEditor/Fixtures"]
        ),

        .target(
            name: "HADashboardUIKit",
            dependencies: [
                "HADashboardKit",
                "HADashboardRuntimeKit",
                "HADashboardStrategiesKit",
                "HADesignSystemKit",
                "HAEntityDisplayKit",
                "HAIconicKit",
                "HAVocabularyKit",
                "SFSafeSymbols",
                .product(name: "HAKit", package: "HAKit"),
            ]
        ),
        .testTarget(
            name: "HADashboardUIKitTests",
            dependencies: ["HADashboardUIKit", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]
        ),

        .target(
            name: "HADashboardPanelsKit",
            dependencies: ["HADashboardUIKit", "SFSafeSymbols", .product(name: "HAKit", package: "HAKit")]
        ),
        .testTarget(
            name: "HADashboardPanelsKitTests",
            dependencies: [
                "HADashboardPanelsKit",
                "SFSafeSymbols",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            exclude: ["__Snapshots__"]
        ),

        // Its files are empty anywhere but on tvOS, so that the package's tests still build for iOS.
        .target(name: "HADashboardTVKit", dependencies: ["HADashboardRuntimeKit"]),
        .testTarget(name: "HADashboardTVKitTests", dependencies: ["HADashboardTVKit"]),

        // The same, on watchOS.
        .target(name: "HADashboardWatchKit", dependencies: ["HADashboardRuntimeKit"]),
        .testTarget(name: "HADashboardWatchKitTests", dependencies: ["HADashboardWatchKit"]),
    ]
)
