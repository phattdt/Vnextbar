// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "SweetCookieKit",
    platforms: [.macOS(.v13)],
    products: [
        .library(name: "SweetCookieKit", targets: ["SweetCookieKit"]),
    ],
    targets: [
        .target(
            name: "SweetCookieKit",
            resources: [.process("Documentation.docc")],
            linkerSettings: [.linkedLibrary("sqlite3")]),
    ])
