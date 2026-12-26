// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "TinyBoard",
    platforms: [
        .macOS(.v15)
    ],
    products: [
        .executable(name: "TinyBoard", targets: ["TinyBoard"])
    ],
    targets: [
        .executableTarget(
            name: "TinyBoard",
            path: "Sources/TinyBoard",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ],
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("Carbon"),
                .linkedFramework("CoreGraphics"),
                .linkedFramework("ImageIO"),
                .linkedFramework("ScreenCaptureKit"),
                .linkedFramework("SwiftUI"),
                .linkedFramework("UniformTypeIdentifiers")
            ]
        ),
        .testTarget(
            name: "TinyBoardTests",
            dependencies: ["TinyBoard"],
            path: "Tests/TinyBoardTests",
            swiftSettings: [
                .swiftLanguageMode(.v6)
            ]
        )
    ]
)
