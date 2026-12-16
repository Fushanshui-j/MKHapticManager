// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKHapticManager",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKHapticManager", targets: ["MKHapticManager"])],
    dependencies: [],
    targets: [
        .target(name: "MKHapticManager", dependencies: [])
    ]
)
