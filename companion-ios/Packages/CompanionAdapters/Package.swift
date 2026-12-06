// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionAdapters",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionAdapters", targets: ["CompanionAdapters"]),
    ],
    dependencies: [
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "CompanionAdapters",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionAdaptersTests",
            dependencies: [
                "CompanionAdapters",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
