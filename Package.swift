// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "TFTMax",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "TFTMaxCore"),
        .executableTarget(name: "TFTMax", dependencies: ["TFTMaxCore"]),
        .testTarget(name: "TFTMaxCoreTests", dependencies: ["TFTMaxCore"]),
    ]
)
