// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "RecipesFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "RecipesFeature", targets: ["RecipesFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionIntelligence"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "RecipesFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
                .product(name: "CompanionIntelligence", package: "CompanionIntelligence"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "RecipesFeatureTests",
            dependencies: [
                "RecipesFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
