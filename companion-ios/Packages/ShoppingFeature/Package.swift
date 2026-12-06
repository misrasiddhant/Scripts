// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "ShoppingFeature",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "ShoppingFeature", targets: ["ShoppingFeature"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "ShoppingFeature",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "ShoppingFeatureTests",
            dependencies: [
                "ShoppingFeature",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
