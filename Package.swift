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
            url: "https://raw.githubusercontent.com/BaiTu-iOS/LogKit/e610ab969adb0edea95e10c7a3883410856ddce6/Vendor/Mars/mars.xcframework.zip",
            checksum: "181fd9953a04015c75e51bfbd2016d9993e8136d52d259c7afb27c8906e2dfc2",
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
