// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "friends-noise",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    products: [
        .library(
            name: "friends-noise",
            targets: ["friends-noise"]
        ),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "friends-noise",
            path: "friends-noise",
            exclude: [],
            sources: ["Sources"],
            resources: [
                .process("Resources")
            ]
        ),
    ]
)
