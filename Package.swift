// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Billing",
    platforms: [.iOS(.v18), .macOS(.v15), .visionOS(.v2)],
    products: [
        .library(name: "Billing", targets: ["Billing"]),
    ],
    targets: [
        .target(name: "Billing"),
        .testTarget(name: "BillingTests", dependencies: ["Billing"]),
    ]
)
