// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MacMuesli",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MacMuesli", targets: ["MacMuesli"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/argmaxinc/WhisperKit.git",
            from: "0.9.0"
        ),
    ],
    targets: [
        .executableTarget(
            name: "MacMuesli",
            dependencies: [
                .product(name: "WhisperKit", package: "WhisperKit"),
            ],
            path: "Sources/MacMuesli",
            resources: []
        ),
    ]
)
