// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "AgentFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "AgentFeature", targets: ["AgentFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionIntelligence"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "AgentFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
                .product(name: "CompanionIntelligence", package: "CompanionIntelligence"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "AgentFeatureTests",
            dependencies: [
                "AgentFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
