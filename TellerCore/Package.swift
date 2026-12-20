// swift-tools-version: 6.2
import PackageDescription

/// TellerCore holds Teller's decision logic: plain Swift with no AppKit or
/// SwiftUI, so every rule can be tested on its own with `swift test`.
let package = Package(
    name: "TellerCore",
    platforms: [.macOS(.v26)],
    products: [
        .library(name: "TellerCore", targets: ["TellerCore"])
    ],
    targets: [
        .target(name: "TellerCore"),
        .testTarget(name: "TellerCoreTests", dependencies: ["TellerCore"]),
    ]
)
