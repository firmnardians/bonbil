// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Bonbil",
    platforms: [.macOS(.v14)],
    targets: [
        .target(name: "SubscriptionCore"),
        .executableTarget(name: "Bonbil", dependencies: ["SubscriptionCore"]),
        .testTarget(name: "BonbilTests", dependencies: ["SubscriptionCore", "Bonbil"]),
    ],
    swiftLanguageModes: [.v5]
)
