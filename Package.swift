// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "VLESSClient",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "VLESSClient",
            targets: ["VLESSClient"])
    ],
    dependencies: [],
    targets: [
        .executableTarget(
            name: "VLESSClient",
            dependencies: [],
            swiftSettings: [
                .unsafeFlags(["-parse-as-library"])
            ]
        )
    ]
)

