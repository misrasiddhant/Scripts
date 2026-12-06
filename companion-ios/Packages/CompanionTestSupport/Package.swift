// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionTestSupport",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionTestSupport", targets: ["CompanionTestSupport"]),
    ],
    dependencies: [
        .package(path: "../CompanionDomain"),
    ],
    targets: [
        .target(
            name: "CompanionTestSupport",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionTestSupportTests",
            dependencies: [
                "CompanionTestSupport",
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
