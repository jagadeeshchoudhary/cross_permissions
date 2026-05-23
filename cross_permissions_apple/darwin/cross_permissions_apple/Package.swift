// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "cross_permissions_apple",
    platforms: [.iOS("14.0"), .macOS("11.0")],
    products: [
        .library(name: "cross-permissions-apple", targets: ["cross_permissions_apple"]),
    ],
    targets: [
        .target(
            name: "cross_permissions_apple",
            path: "Sources/cross_permissions_apple"
        ),
    ]
)
