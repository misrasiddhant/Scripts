// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionWidgets",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionWidgets", targets: ["CompanionWidgets"]),
    ],
    dependencies: [
        .package(path: "../CompanionDesignSystem"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionPersistence"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "CompanionWidgets",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "CompanionDesignSystem", package: "CompanionDesignSystem"),
                .product(name: "CompanionPersistence", package: "CompanionPersistence"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionWidgetsTests",
            dependencies: [
                "CompanionWidgets",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
