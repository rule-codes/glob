// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "glob",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Glob", targets: ["Glob"]),

        .library(name: "Glob Foundation Integration", targets: ["Glob Foundation Integration"]),
        .library(name: "Glob Test Support", targets: ["Glob Test Support"]),
    ],
    traits: [
        .trait(name: "Parser", description: "Absorbed Parser integration")
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/ascii",
            branch: "main"
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/checkpoint", branch: "main"),
        .package(url: "https://github.com/rule-codes/cursor", branch: "main"),
        .package(url: "https://github.com/rule-codes/iterator", branch: "main"),
        .package(url: "https://github.com/rule-codes/parser", branch: "main"),
    ],
    targets: [
        .target(
            name: "Glob",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Checkpoint", package: "checkpoint"),
                .product(name: "Cursor", package: "cursor"),
                .product(name: "Iterator", package: "iterator"),
                .product(name: "Parser", package: "parser"),
            ],
            path: "Sources/Glob"
        ),

        .target(
            name: "Glob Foundation Integration",
            dependencies: [
                .target(name: "Glob")
            ],
            path: "Sources/Glob Foundation Integration"
        ),
        .target(
            name: "Glob Test Support",
            dependencies: [
                .target(name: "Glob")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Glob Tests",
            dependencies: [
                .target(name: "Glob"),
                .target(name: "Glob Test Support"),
            ],
            path: "Tests/Glob Tests"
        ),
        .testTarget(
            name: "Absorbed swift-glob-parser Glob Parser Tests",
            dependencies: [.product(name: "Byte", package: "byte"), .product(name: "Cursor", package: "cursor"), .target(name: "Glob"), .product(name: "Parser", package: "parser")],
            path: "Tests/Absorbed/swift-glob-parser/Glob Parser Tests"
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
