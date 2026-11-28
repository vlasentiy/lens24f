// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "lens24f",
    platforms: [
        .iOS("15.6"),
    ],
    products: [
        .library(name: "lens24f", targets: ["lens24f"]),
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework"),
    ],
    targets: [
        // Populated by lens24f.podspec prepare_command (lens24f-ios git tag) or maintainer build.
        .binaryTarget(
            name: "Lens24",
            path: "../Frameworks/Lens24.xcframework"
        ),
        .target(
            name: "lens24f",
            dependencies: [
                "Lens24",
                .product(name: "FlutterFramework", package: "FlutterFramework"),
            ],
            path: "Sources/lens24f",
            resources: [
                .process("PrivacyInfo.xcprivacy"),
            ]
        ),
    ]
)
