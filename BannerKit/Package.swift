// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "BannerKit",
    platforms: [.iOS(.v15)],
    products: [
        .library(name: "BannerKit", targets: ["BannerKit"])
    ],
    targets: [
        .target(name: "BannerKit"),
        .testTarget(name: "BannerKitTests", dependencies: ["BannerKit"])
    ]
)
