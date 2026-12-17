// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "MKNavigation",
    platforms: [.iOS(.v16)],
    products: [.library(name: "MKNavigation", targets: ["MKNavigation"])],
    dependencies: [],
    targets: [
        .target(name: "MKNavigation", dependencies: [])
    ]
)
