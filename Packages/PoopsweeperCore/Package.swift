// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PoopsweeperCore",
    platforms: [
        .iOS(.v17),
        .macOS(.v14),
    ],
    products: [
        .library(name: "PoopsweeperCore", targets: ["PoopsweeperCore"]),
    ],
    targets: [
        .target(
            name: "PoopsweeperCore",
            swiftSettings: [.enableExperimentalFeature("StrictConcurrency")]
        ),
        .testTarget(
            name: "PoopsweeperCoreTests",
            dependencies: ["PoopsweeperCore"]
        ),
    ]
)
