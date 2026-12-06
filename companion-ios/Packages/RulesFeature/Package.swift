// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "RulesFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "RulesFeature", targets: ["RulesFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionIntelligence"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "RulesFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
                .product(name: "CompanionIntelligence", package: "CompanionIntelligence"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "RulesFeatureTests",
            dependencies: [
                "RulesFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
