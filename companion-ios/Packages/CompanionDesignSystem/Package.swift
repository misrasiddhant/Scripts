// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionDesignSystem",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionDesignSystem", targets: ["CompanionDesignSystem"]),
    ],
    dependencies: [
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "CompanionDesignSystem",
            dependencies: [],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionDesignSystemTests",
            dependencies: [
                "CompanionDesignSystem",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
