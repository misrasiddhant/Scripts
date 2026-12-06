// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionDomain",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionDomain", targets: ["CompanionDomain"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "CompanionDomain",
            dependencies: [],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionDomainTests",
            dependencies: [
                "CompanionDomain",
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
