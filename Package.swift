// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TimeTracker",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(
            name: "TimeTracker",
            targets: ["TimeTracker"]
        )
    ],
    dependencies: [
    ],
    targets: [
        .executableTarget(
            name: "TimeTracker",
            dependencies: [],
            path: "Sources/TimeTracker",
            linkerSettings: [
                .linkedFramework("EventKit"),
                .linkedFramework("AppKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("Charts")
            ]
        )
    ]
)
