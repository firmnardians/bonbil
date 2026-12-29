// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Bonbil",
    platforms: [.macOS(.v14)],
    dependencies: [
        // Installs new versions of the app. Pinned, because it replaces the app on people's Macs.
        .package(url: "https://github.com/sparkle-project/Sparkle", exact: "2.11.1"),
    ],
    targets: [
        .target(name: "SubscriptionCore"),
        .executableTarget(name: "Bonbil", dependencies: ["SubscriptionCore", .product(name: "Sparkle", package: "Sparkle")]),
        .testTarget(name: "BonbilTests", dependencies: ["SubscriptionCore", "Bonbil"]),
    ],
    swiftLanguageModes: [.v5]
)
