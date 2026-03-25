// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "PRIZMWallet",
    platforms: [.iOS(.v16)],
    products: [
        .library(name: "PRIZMWallet", targets: ["PRIZMWallet"])
    ],
    dependencies: [],
    targets: [
        .target(
            name: "PRIZMWallet",
            path: "PRIZMWallet/Sources"
        )
    ]
)
