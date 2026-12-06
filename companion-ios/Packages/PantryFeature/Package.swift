// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "PantryFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "PantryFeature", targets: ["PantryFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "PantryFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "PantryFeatureTests",
            dependencies: [
                "PantryFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
