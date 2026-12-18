// swift-tools-version: 6.0
// Created by yuxilong on 2026/10/22.

import PackageDescription

let package = Package(
    name: "LogKit",
    platforms: [.iOS(.v15), .macOS(.v12)],
    products: [
        .library(name: "LogKit", targets: ["LogKit", "LogCore"]),
        .library(name: "LogKitConsole", targets: ["LogKitConsole"]),
    ],
    targets: [
        .binaryTarget(
            name: "mars",
            url: "https://raw.githubusercontent.com/BaiTu-iOS/LogKit/868026acdf62b2ac17f70e60b6a054a3d84ed0fb/Vendor/Mars/mars.xcframework.zip",
            checksum: "a5c154de826151fc8b46393c24b7ce20296667435803d6fd4f658506ff5ea4d3",
        ),
        .target(name: "LogCore"),
        .target(
            name: "LogKitConsole",
            dependencies: ["LogCore"],
            swiftSettings: [.swiftLanguageMode(.v5)],
            linkerSettings: [.linkedLibrary("sqlite3", .when(platforms: [.iOS], configuration: .debug))],
        ),
        .target(
            name: "LogKit",
            dependencies: [
                "LogCore",
                .target(name: "mars", condition: .when(platforms: [.iOS])),
            ],
            linkerSettings: [
                .linkedFramework("CoreTelephony", .when(platforms: [.iOS])),
                .linkedFramework("SystemConfiguration", .when(platforms: [.iOS])),
                .linkedLibrary("c++", .when(platforms: [.iOS])),
                .linkedLibrary("resolv.9", .when(platforms: [.iOS])),
                .linkedLibrary("z", .when(platforms: [.iOS])),
            ],
        ),
        .testTarget(name: "LogObservationTests", dependencies: ["LogCore"]),
        .testTarget(name: "LogChannelTests", dependencies: ["LogKit"]),
    ],
)
