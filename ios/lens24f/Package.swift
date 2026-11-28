// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "lens24f",
    platforms: [
        .iOS("15.0")
    ],
    products: [
        .library(name: "lens24f", targets: ["lens24f"])
    ],
    dependencies: [
        .package(path:"/Users/dn240293avo/Projects/home/ios/lens24")
        //.package(url: "https://github.com/vlasentiy/Lens24_iOS.git", exact: "0.0.1")
    ],
    targets: [
        .target(
            name: "lens24f",
            dependencies: [
                .product(name: "Lens24", package: "Lens24")
            ],
            resources: [
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
