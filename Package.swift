// swift-tools-version:5.9
import PackageDescription

// Home Assistant dashboards, from the configuration to the screen, one product per layer:
//
// - HADashboardKit reads a dashboard's configuration into a typed model, and does nothing else.
//   Foundation and Yams (for YAML) only, every platform.
// - HAEntityDisplay writes an entity's state and attributes as the frontend does.
// - HADashboardStrategies generates the dashboards the frontend generates (the home overview, an
//   area, the summaries).
// - HADashboardRuntime holds what a dashboard runs on, without drawing it: the states, the rules of
//   each kind of entity, the server's answers.
// - HADashboardUI draws a dashboard with SwiftUI, and HADashboardPanels the built-in pages beside
//   the dashboards (calendar, to-do lists, energy, history, logbook, map, settings pages).
//
// Take only the layers you need: a product's dependencies are fetched only when it is used. The
// last four are developed in the Home Assistant iOS app's repository and published here by
// Scripts/publish_from_ios.py. See README.md.
let package = Package(
    name: "HADashboardKit",
    platforms: [
        .iOS("16.4"),
        .macOS(.v13),
        .tvOS(.v16),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        .library(name: "HADashboardKit", targets: ["HADashboardKit"]),
        .library(name: "HAEntityDisplay", targets: ["HAEntityDisplay"]),
        .library(name: "HADashboardStrategies", targets: ["HADashboardStrategies"]),
        .library(name: "HADashboardRuntime", targets: ["HADashboardRuntime"]),
        .library(name: "HADashboardUI", targets: ["HADashboardUI"]),
        .library(name: "HADashboardPanels", targets: ["HADashboardPanels"]),
    ],
    dependencies: [
        .package(url: "https://github.com/jpsim/Yams.git", .upToNextMajor(from: "6.0.0")),
        .package(url: "https://github.com/home-assistant/HAKit.git", from: "0.4.21"),
        .package(url: "https://github.com/SFSafeSymbols/SFSafeSymbols", .upToNextMajor(from: "7.0.0")),
        .package(url: "https://github.com/bgoncal/HAVocabulary.git", from: "0.1.1"),
        .package(url: "https://github.com/bgoncal/HAIconic.git", from: "0.1.0"),
        .package(url: "https://github.com/bgoncal/HADesignSystem.git", from: "0.1.3"),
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

        .target(name: "HAEntityDisplay"),
        .testTarget(
            name: "HAEntityDisplayTests",
            dependencies: ["HAEntityDisplay", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]
        ),

        .target(name: "HADashboardStrategies", dependencies: ["HADashboardKit"]),
        .testTarget(
            name: "HADashboardStrategiesTests",
            dependencies: [
                "HADashboardStrategies",
                "HADashboardKit",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            exclude: ["__Snapshots__"]
        ),

        .target(
            name: "HADashboardRuntime",
            dependencies: [
                "HADashboardKit",
                "HADashboardStrategies",
                "HAEntityDisplay",
                "HAIconic",
                "HAVocabulary",
                .product(name: "HAKit", package: "HAKit"),
            ]
        ),
        .testTarget(
            name: "HADashboardRuntimeTests",
            dependencies: ["HADashboardRuntime", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]
        ),

        .target(
            name: "HADashboardUI",
            dependencies: [
                "HADashboardKit",
                "HADashboardRuntime",
                "HADashboardStrategies",
                "HADesignSystem",
                "HAEntityDisplay",
                "HAIconic",
                "HAVocabulary",
                "SFSafeSymbols",
                .product(name: "HAKit", package: "HAKit"),
            ]
        ),
        .testTarget(
            name: "HADashboardUITests",
            dependencies: ["HADashboardUI", .product(name: "SnapshotTesting", package: "swift-snapshot-testing")],
            exclude: ["__Snapshots__"]
        ),

        .target(
            name: "HADashboardPanels",
            dependencies: ["HADashboardUI", "SFSafeSymbols", .product(name: "HAKit", package: "HAKit")]
        ),
        .testTarget(
            name: "HADashboardPanelsTests",
            dependencies: [
                "HADashboardPanels",
                "SFSafeSymbols",
                .product(name: "SnapshotTesting", package: "swift-snapshot-testing"),
            ],
            exclude: ["__Snapshots__"]
        ),
    ]
)
