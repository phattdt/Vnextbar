// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Vortex",
    platforms: [.iOS(.v15), .macOS(.v13)],
    products: [
        .library(name: "Vortex", targets: ["Vortex"]),
    ],
    targets: [
        .target(
            name: "Vortex",
            resources: [.process("Resources/Assets.xcassets")]),
    ])
