// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Billing",
    defaultLocalization: "en",
    platforms: [.iOS(.v18), .macOS(.v15), .visionOS(.v2)],
    products: [
        .library(name: "Billing", targets: ["Billing"]),
    ],
    targets: [
        .target(name: "Billing", resources: [.process("Resources")]),
        .testTarget(name: "BillingTests", dependencies: ["Billing"]),
    ]
)
