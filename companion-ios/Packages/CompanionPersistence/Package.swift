// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionPersistence",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionPersistence", targets: ["CompanionPersistence"]),
    ],
    dependencies: [
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
    ],
    targets: [
        .target(
            name: "CompanionPersistence",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionPersistenceTests",
            dependencies: [
                "CompanionPersistence",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
