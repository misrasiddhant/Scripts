// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "InboxFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "InboxFeature", targets: ["InboxFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionIntelligence"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "InboxFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
                .product(name: "CompanionIntelligence", package: "CompanionIntelligence"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "InboxFeatureTests",
            dependencies: [
                "InboxFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
