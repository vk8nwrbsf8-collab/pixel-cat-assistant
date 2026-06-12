// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "PixelCatAssistant",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(name: "PixelCatAssistantMac", targets: ["PixelCatAssistantMac"])
    ],
    targets: [
        .target(name: "PixelCatAssistantCore"),
        .executableTarget(
            name: "PixelCatAssistantMac",
            dependencies: ["PixelCatAssistantCore"]
        ),
        .testTarget(
            name: "PixelCatAssistantMacTests",
            dependencies: ["PixelCatAssistantCore"]
        )
    ]
)
