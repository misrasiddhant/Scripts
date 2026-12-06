// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionIntelligence",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionIntelligence", targets: ["CompanionIntelligence"]),
    ],
    dependencies: [
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "CompanionIntelligence",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionIntelligenceTests",
            dependencies: [
                "CompanionIntelligence",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
