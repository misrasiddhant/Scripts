// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "CompanionIntents",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
    ],
    products: [
        .library(name: "CompanionIntents", targets: ["CompanionIntents"]),
    ],
    dependencies: [
        .package(path: "../AgentFeature"),
        .package(path: "../AssistantFeature"),
        .package(path: "../CompanionDomain"),
        .package(path: "../CompanionTestSupport"),
        .package(path: "../MealPlanningFeature"),
        .package(path: "../PantryFeature"),
        .package(path: "../RecipesFeature"),
        .package(path: "../ShoppingFeature"),
        .package(path: "../TodosFeature"),
    ],
    targets: [
        .target(
            name: "CompanionIntents",
            dependencies: [
                .product(name: "CompanionDomain", package: "CompanionDomain"),
                .product(name: "MealPlanningFeature", package: "MealPlanningFeature"),
                .product(name: "RecipesFeature", package: "RecipesFeature"),
                .product(name: "PantryFeature", package: "PantryFeature"),
                .product(name: "ShoppingFeature", package: "ShoppingFeature"),
                .product(name: "TodosFeature", package: "TodosFeature"),
                .product(name: "AgentFeature", package: "AgentFeature"),
                .product(name: "AssistantFeature", package: "AssistantFeature"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
        .testTarget(
            name: "CompanionIntentsTests",
            dependencies: [
                "CompanionIntents",
                .product(name: "CompanionTestSupport", package: "CompanionTestSupport"),
            ],
            swiftSettings: [.swiftLanguageMode(.v6)]
        ),
    ]
)
