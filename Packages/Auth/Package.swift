// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "Auth",
    platforms: [.iOS(.v18), .macOS(.v15)],
    products: [
        .library(name: "Auth", targets: ["Auth"])
    ],
    targets: [
        .target(name: "Auth"),
        .testTarget(name: "AuthTests", dependencies: ["Auth"])
    ]
)
